import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/coach/main/view/coach_main_page.dart';
import 'package:gymtactx/features/coach/gym/view/coach_gym_page.dart';
import 'package:gymtactx/features/gym_inventory/widget/gym_machine_tile.dart';
import 'package:gymtactx/features/machine_faults/view/machine_faults_page.dart';
import 'package:gymtactx/features/machine_intelligence/controller/machine_controller.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_risk_assessment.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_prediction_provider.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_analysis_service.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_risk_engine.dart';
import 'package:gymtactx/features/machine_intelligence/view/machine_intelligence_page.dart';
import 'package:gymtactx/features/machine_intelligence/view/machine_detail_page.dart';
import 'package:gymtactx/features/machine_intelligence/widget/machine_widgets.dart';
import 'fixtures.dart';

/// Delay only the first call. All forecast values come from the real rule engine.
class _Gate implements MachinePredictionProvider {
  final gate = Completer<void>();
  final engine = RuleBasedMachineRiskEngine();
  int calls = 0;
  @override
  Future<MachineRiskForecast> predict(MachinePredictionRequest request) async {
    if (++calls == 1) await gate.future;
    return engine.predict(request);
  }
}

void main() {
  testWidgets('existing fault page updates shared snapshot without changing inventory', (t) async {
    final r = Rig(machines: [machine(status: broken)],
        reports: [fault(14, resolved: false, text: 'Motor çalışmıyor. ' * 12)]);
    final c = MachineController(r.store, r.faults, now);
    addTearDown(() { c.dispose(); r.dispose(); });
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(390, 1300);
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(MaterialApp(home: MachineFaultsPage(store: r.faults)));
    await t.pumpAndSettle();
    final prior = c.history('m');
    expect(prior.faultRecords.single.fault.isReported, isTrue);
    final action = find.text(mi.machineFaultUpdateStatus);
    await t.ensureVisible(action);
    await t.tap(action);
    await t.pumpAndSettle();
    expect(c.history('m').faultRecords.single.fault.isUnderMaintenance, isTrue);
    expect(c.history('m').faultRecords.single.id, prior.faultRecords.single.id);
    expect(c.find('m')!.risk.openFault, isTrue);
    expect(c.find('m')!.risk.awaitingRelease, isTrue);
    expect(r.inventory.getMachine('m')!.isFaulty, isTrue);
    expect(t.takeException(), isNull);
  });

  testWidgets('loading, provider error and retry without stale state', (t) async {
    final r = Rig()..populate();
    final gate = _Gate();
    final c = MachineController(r.store, r.faults, now,
        analysisService: MachineAnalysisService(provider: gate));
    addTearDown(() { c.dispose(); r.dispose(); });
    await t.pumpWidget(MaterialApp(home: MachineIntelligencePage(c)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    gate.gate.completeError(const MachinePredictionException(PredictionFailure.unavailable));
    await t.pumpAndSettle();
    expect(find.text(mi.miError), findsOneWidget);
    await t.tap(find.text(mi.coachDashboardRetry));
    await t.pumpAndSettle();
    expect(gate.calls, 2);
    expect(c.failed, isFalse);
    expect(c.find('m'), isNotNull);
    expect(find.text(mi.miGym), findsOneWidget);
  });

  testWidgets('late responses cannot replace newer inventory or selected machine', (t) async {
    final r = Rig()..populate();
    final gate = _Gate();
    final c = MachineController(r.store, r.faults, now,
        analysisService: MachineAnalysisService(provider: gate));
    addTearDown(() { c.dispose(); r.dispose(); });
    await t.pump();
    expect(gate.calls, 1);
    r.inventory.addMachine(machine(id: 'n'));
    r.inventory.updateMachine(machine(name: 'Yeni'));
    await t.pump();
    final item = c.find('m')!;
    expect(item.maintenance.machine.name, 'Yeni');
    c.selected.value = 'n';
    final cached = c.usage(item, 7);
    expect(c.usage(item, 7), same(cached));
    gate.gate.complete();
    await t.pump();
    expect(c.selected.value, 'n');
    expect(c.find('m'), same(item));
    expect(gate.calls, 3);
    r.store.addUsage(use(100));
    r.store.saveMaintenance(service(-1, planned: true));
    await t.pump();
    expect(c.find('m'), isNot(same(item)));
    expect(() => c.usage(item, 7), throwsStateError);
    expect(gate.calls, 5);
    r.inventory.removeMachine('n');
    await t.pump();
    expect(c.selected.value, 'm');
  });

  testWidgets('access revoked during prediction discards response', (t) async {
    final r = Rig()..populate();
    addTearDown(r.dispose);
    final gate = _Gate();
    final pending = MachineAnalysisService(provider: gate).analyze(
        store: r.store, machineId: 'm', asOf: now);
    await t.pump();
    r.live = false;
    gate.gate.complete();
    await expectLater(pending, throwsA(isA<MachinePredictionException>().having(
      (e) => e.reason, 'reason', PredictionFailure.accessDenied)));
  });

  testWidgets('coach tabs share inventory, logout closes analysis, verified has no demo', (t) async {
    final session = AppSession.shared;
    session.startDemo('antrenor');
    addTearDown(() => session.start(AppSession.demoIdentity));
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(420, 4800);
    addTearDown(t.view.resetDevicePixelRatio);
    addTearDown(t.view.resetPhysicalSize);
    await t.pumpWidget(const MaterialApp(home: CoachMainPage(gymId: gym, coachId: 'coach_001')));
    await t.pumpAndSettle();
    final c = t.widget<MachineDashboardCard>(find.byType(MachineDashboardCard)).controller;
    expect(c.summary!.machines, hasLength(6));
    expect(c.store.isDemo, isTrue);
    await t.tap(find.byIcon(Icons.business_outlined).last);
    await t.pumpAndSettle();
    expect(t.widget<CoachGymPage>(find.byType(CoachGymPage)).intelligence, same(c));
    await t.tap(find.byType(GymMachineTile).first);
    await t.pumpAndSettle();
    expect(find.byType(MachineDetailPage), findsOneWidget);
    session.startVerified((accountId: 'coach_001', gymId: gym, memberId: 'x'));
    await t.pumpAndSettle();
    expect(c.active, isFalse);
    expect(find.text(mi.miClosed), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    final current = t.widget<CoachGymPage>(find.byType(CoachGymPage)).intelligence!;
    expect(current.store.isDemo, isFalse);
    expect(current.store.inventory.machines, isEmpty);
    expect(find.byType(GymMachineTile), findsNothing);
    expect(t.takeException(), isNull);
  });
}
