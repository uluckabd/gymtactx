import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_status_history_tracker.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_maintenance_record.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_usage_analysis.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_risk_config.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_cost_analysis.dart';
import 'fixtures.dart';

void main() {
  for (final hours in [0, -1]) {
    test('usage rejects $hours hour intervals', () {
      expect(() => use(1, hours: hours), throwsArgumentError);
    });
  }
  for (final cost in [-1.0, double.nan, double.infinity, double.negativeInfinity]) {
    test('invalid money and nonpositive model parameters $cost', () {
      expect(() => service(1, cost: cost), throwsArgumentError);
      expect(() => service(1, partsCost: cost), throwsArgumentError);
      expect(() => MachineRiskConfig(increase: cost), throwsArgumentError);
      expect(() => recordedSum([cost]), throwsArgumentError);
    });
  }
  test('record constraints and optional fields', () {
    expect(() => use(1, id: ' '), throwsArgumentError);
    expect(() => fault(1, id: ''), throwsArgumentError);
    expect(() => service(1, id: ''), throwsArgumentError);
    expect(() => service(1, cost: 1, partsCost: 2), throwsArgumentError);
    expect(() => service(1, cost: 0, currency: ''), throwsArgumentError);
    expect(() => MachineTimeRange(now, ago(1)), throwsArgumentError);
    expect(() => change(1, active, active), throwsArgumentError);
    expect(() => MachineMaintenanceRecord(id: 'x', machineId: 'm', gymId: gym,
        type: MachineMaintenanceType.corrective, status: MachineMaintenanceStatus.completed,
        scheduledAt: now, completedAt: ago(1)), throwsArgumentError);
    expect(service(2).cost, isNull);
    expect(fault(1, resolved: false).resolutionDuration, isNull);
    expect(fault(2).resolutionDuration, const Duration(hours: 6));
    expect(change(1, active, broken).changedBy, isNull);
  });

  test('snapshot validates every record scope and freezes collections', () {
    expect(() => snapshot(uses: [use(2, gymId: 'x')]), throwsArgumentError);
    expect(() => snapshot(uses: [use(2, demo: false)]), throwsArgumentError);
    expect(() => snapshot(services: [service(2, mid: 'exercise')]), throwsArgumentError);
    expect(() => snapshot(faults: [fault(2, mid: 'other')]), throwsArgumentError);
    final parts = ['Kayış'];
    final data = snapshot(services: [service(2, parts: parts)]);
    parts.clear();
    expect(data.maintenanceRecords.single.replacedParts, ['Kayış']);
    expect(data.maintenanceRecords.single.replacedParts.clear, throwsUnsupportedError);
    expect(data.usageRecords.clear, throwsUnsupportedError);
    expect(data.faultRecords.clear, throwsUnsupportedError);
    expect(data.statusRecords.clear, throwsUnsupportedError);
  });

  test('repository rejects mismatches, duplicates, retired IDs and expired reads', () async {
    final r = Rig();
    addTearDown(r.dispose);
    expect(r.store.addUsage(use(2)), isTrue);
    expect(r.store.addUsage(use(2)), isFalse);
    expect(() => r.store.addUsage(use(3, gymId: 'other')), throwsArgumentError);
    expect(() => r.store.addUsage(use(3, demo: false)), throwsArgumentError);
    expect(() => r.store.addUsage(use(3, mid: 'exercise')), throwsArgumentError);
    expect((await r.load()).usageRecords, hasLength(1));
    expect(r.inventory.removeMachine('m'), isTrue);
    expect(r.inventory.addMachine(machine()), isFalse);
    await expectLater(r.load(), throwsArgumentError);
    r.live = false;
    await expectLater(r.load(), throwsStateError);
    expect(() => r.store.addUsage(use(4)), throwsStateError);
  });

  test('tracker observes transitions only and respects actual actor and disposal', () async {
    final r = Rig();
    addTearDown(r.dispose);
    final tracker = MachineStatusHistoryTracker(historyStore: r.store,
        coachId: 'viewer', now: () => now);
    r.inventory.updateMachine(machine(name: 'Yeni', image: 'photo'));
    r.inventory.addMachine(machine(id: 'x', status: broken));
    r.inventory.removeMachine('x');
    r.inventory.updateMachine(machine(status: broken), actorId: 'technician');
    r.inventory.updateMachine(machine(status: broken));
    r.inventory.updateMachine(machine(status: repair));
    r.inventory.updateMachine(machine());
    final records = (await r.load()).statusRecords;
    expect(records.map((e) => e.newStatus), [broken, repair, active]);
    expect(records.map((e) => e.changedBy), ['technician', null, null]);
    expect(r.store.addStatusRecord(records.first), isFalse);
    r.live = false;
    r.inventory.updateMachine(machine(status: broken));
    tracker.dispose();
    r.live = true;
    r.inventory.updateMachine(machine(status: repair));
    expect((await r.load()).statusRecords, hasLength(3));
  });

  test('live fault transitions preserve identity and do not reactivate equipment', () async {
    final r = Rig(machines: [machine(status: broken)], reports: [fault(10, resolved: false)]);
    addTearDown(r.dispose);
    final before = (await r.load()).faultRecords.single;
    expect(r.faults.advance(before.fault), isTrue);
    expect(r.faults.advance(before.fault), isFalse);
    expect(r.faults.advance(r.faults.faults.single), isTrue);
    final current = (await r.load()).faultRecords.single;
    expect(current.isResolved, isTrue);
    expect(current.reportedAt, before.reportedAt);
    expect(before.isResolved, isFalse);
    expect(r.inventory.getMachine('m')!.isFaulty, isTrue);
  });

  test('maintenance lifecycle rejects illegal edits and preserves parts and costs', () async {
    final r = Rig(machines: [machine(status: broken)]);
    addTearDown(r.dispose);
    final store = r.store;
    final record = service(-1, planned: true);
    expect(store.planMaintenance(record, asOf: now), isTrue);
    expect(store.saveMaintenance(record), isFalse);
    expect(store.completeMaintenance(record.id, asOf: now), isFalse);
    expect(store.rescheduleMaintenance(record.id, ago(1), asOf: now), isFalse);
    expect(store.rescheduleMaintenance(record.id, ago(-2), asOf: now), isTrue);
    expect(store.startMaintenance(record.id, asOf: ago(-2)), isTrue);
    expect(store.startMaintenance(record.id, asOf: ago(-2)), isFalse);
    expect(store.completeMaintenance(record.id, asOf: now), isFalse);
    expect(store.updateMaintenanceDetails(record.id, asOf: ago(-2),
        notes: 'Kontrol', parts: ['Kayış'], cost: 140, partsCost: 40, currency: 'TRY'), isTrue);
    expect(store.completeMaintenance(record.id, asOf: ago(-3)), isTrue);
    expect(store.cancelMaintenance(record.id, asOf: ago(-4)), isFalse);
    expect(store.updateMaintenanceDetails(record.id, asOf: ago(-4), cost: 0), isFalse);
    final done = (await r.load()).maintenanceRecords.single;
    expect(done.cost, 140);
    expect(done.partsCost, 40);
    expect(done.replacedParts, ['Kayış']);
    expect(done.startedAt, ago(-2));
    expect(r.inventory.getMachine('m')!.isFaulty, isTrue);
    expect(store.saveMaintenance(service(-5, planned: true)), isTrue);
    expect(store.cancelMaintenance('s-5', asOf: now), isTrue);
    expect(store.startMaintenance('s-5', asOf: now), isFalse);
  });
}
