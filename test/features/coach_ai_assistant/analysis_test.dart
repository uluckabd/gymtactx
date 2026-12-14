import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/coach/dashboard/data/mock_coach_dashboard_repository.dart';
import 'package:gymtactx/features/coach/dashboard/model/coach_dashboard_model.dart';
import 'package:gymtactx/features/coach_ai_assistant/data/coach_assistant_adapters.dart';
import 'package:gymtactx/features/coach_ai_assistant/data/coach_program_equipment_source.dart';
import 'package:gymtactx/features/coach_ai_assistant/service/coach_daily_briefing_service.dart';
import 'package:gymtactx/features/coach_ai_assistant/model/coach_athlete_evaluation.dart';
import 'package:gymtactx/features/coach_ai_assistant/model/coach_machine_evaluation.dart';
import 'package:gymtactx/features/coach_ai_assistant/model/coach_recommendation.dart';
import 'package:gymtactx/features/coach_ai_assistant/service/coach_recommendation_engine.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_risk_assessment.dart';
import 'package:gymtactx/features/machine_intelligence/data/machine_history_store.dart';
import 'package:gymtactx/features/machine_intelligence/model/gym_machine_economic_summary.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_analysis_service.dart';
import 'fixture.dart';

class _Dashboard extends MockCoachDashboardRepository {
  final gate = Completer<CoachDashboardModel>();
  int calls = 0;
  @override
  Future<CoachDashboardModel> fetchDashboard({required String gymId}) {
    calls++;
    return gate.future;
  }
}

class _Links implements CoachProgramEquipmentSource {
  @override
  Future<ProgramEquipment?> load(CoachAssistantScope scope, String memberId) async =>
      (scope: scope, memberId: memberId, programId: 'p-$memberId',
       updatedAt: now, groupIds: memberId == 'member_001' ? {'koşu bandı'} : <String>{});
}

class _Archive extends MachineAnalysisService {
  @override
  Future<GymMachineEconomicSummary> summarize({
    required MachineHistoryStore store,
    required DateTime asOf,
    Duration lookback = const Duration(days: 90),
    RiskPeriod forecastPeriod = RiskPeriod.days30,
    Map<String, MachineAnalysisOptions> options = const {},
  }) async {
    final settings = options['m']!;
    final old = await analyze(store: store, machineId: 'm', asOf: ago(25),
        options: MachineAnalysisOptions(policies: settings.policies));
    return super.summarize(store: store, asOf: asOf, options: {
      'm': MachineAnalysisOptions(onSnapshot: settings.onSnapshot,
          onInputs: settings.onInputs, archive: [old.risk],
          policies: settings.policies, profile: settings.profile),
    });
  }
}

void main() {
  test('program availability requires explicit group link and authorized ID', () async {
    final s = Fixture().assistant;
    final report = await CoachDailyBriefingService(scope: s.scope,
        athletes: s.athleteAnalysis, machines: s.machineAnalysis,
        capacity: s.capacityAnalysis, programs: _Links()).today();
    final item = report.recommendations.singleWhere((r) =>
        r.reason == 'programEquipmentUnavailable');
    expect(item.target.memberId, 'member_001');
    expect(item.evidence.single.detail.parameters['available'], 0);
    expect(report.sources[BriefingSource.programEquipment], AssistantCoverage.sufficient);
  });

  test('a new inventory revision replaces the previous machine overview', () async {
    final f = Fixture();
    final api = f.assistant.machineAnalysis!;
    final original = (await api.overview()).data!;
    expect(original.ids(MachineGroup.insufficientData), contains('LP-002'));
    expect(f.rig.inventory.removeMachine('LP-002'), isTrue);
    final next = (await api.overview()).data!;
    expect(next.machines.containsKey('LP-002'), isFalse);
    expect(next.machines.keys, contains('TR-003'));
  });
  test('observed rise uses archived score, not the projected series', () async {
    final rig = Rig()..populate(recent: 8, prior: 1);
    final f = Fixture(input: rig, analysis: _Archive());
    final m = (await f.assistant.machineAnalysis!.machine('m')).data!;
    expect(m.previousAt, ago(25));
    expect(m.observedChange, greaterThan(0));
    expect(m.groups, contains(MachineGroup.risingIndicator));
    final source = f.controller.find('m')!;
    expect(m.observedChange, source.risk.score.value! -
        source.forecast.history.firstWhere((p) => p.date == ago(25)).score!.value!);
  });

  test('member revision discards pending result and keeps other IDs cached', () async {
    final api = Fixture().assistant.athleteAnalysis!;
    final other = await api.member('member_002');
    final pending = api.member('member_001');
    api.invalidateMember('member_001');
    expect((await pending).data, isNull);
    expect((await api.member('member_001')).data, isNotNull);
    expect((await api.member('member_002')).data, same(other.data));
  });

  test('zero capacity never yields a fabricated occupancy rate', () async {
    final d = _Dashboard();
    final value = await MockCoachDashboardRepository().fetchDashboard(gymId: gym);
    d.gate.complete(value.copyWith(gymCapacity: 0));
    final result = await Fixture(repository: d).assistant.capacityAnalysis!.analyze();
    expect(result.coverage, AssistantCoverage.partial);
    expect(result.data!.current!.ratio, isNull);
    expect(result.data!.current!.people, 68);
  });
  test('all sources share scope and reject other gyms and unknown records', () async {
    final s = Fixture().assistant;
    final data = await s.load(memberIds: {'member_001', 'foreign'});
    expect(data.athletes!.data!.athletes.single.memberId, 'member_001');
    expect(data.athletes!.issue, AssistantIssue.accessDenied);
    expect(data.machines!.data, hasLength(2));
    expect(data.gym!.data!.occupancy, 68);
    expect(() => CoachAssistantScope(AppSession.shared, 'other', DemoAccount.coachId),
        throwsStateError);
    expect((await s.athleteAnalysis!.member('foreign')).issue, AssistantIssue.accessDenied);
    expect((await s.machineAnalysis!.machine('foreign')).data, isNull);
    AppSession.shared.end();
    expect(data.gym!.data, isNull);
    await expectLater(s.load(), throwsStateError);
  });

  test('late dashboard cannot cross session or use verified demo data', () async {
    final dashboard = _Dashboard();
    final f = Fixture(repository: dashboard);
    final result = f.assistant.load(categories: {AssistantCategory.gym});
    AppSession.shared.startVerified((accountId: DemoAccount.coachId, gymId: gym, memberId: 'x'));
    dashboard.gate.completeError(StateError('offline'));
    await expectLater(result, throwsStateError);
    final scope = CoachAssistantScope(AppSession.shared, gym, DemoAccount.coachId);
    expect(scope.isDemo, isFalse);
    await expectLater(f.assistant.gym!.load(scope, now), throwsStateError);
    expect((f.assistant.machines as IntelligenceAssistantMachines).valid(scope), isFalse);
  });

  test('dashboard failure preserves independent machine and capacity sections', () async {
    final d = _Dashboard();
    final s = Fixture(repository: d).assistant;
    final context = s.load();
    final capacity = s.capacityAnalysis!.analyze();
    d.gate.completeError(StateError('offline'));
    final data = await context;
    expect(d.calls, 1);
    expect(data.gym!.coverage, AssistantCoverage.failed);
    expect(data.machines!.data, isNotEmpty);
    expect(data.athletes!.data!.authorizedIds, isNotEmpty);
    final partial = await capacity;
    expect(partial.data!.current, isNull);
    expect(partial.data!.equipment, isNotEmpty);
    expect(partial.issue, AssistantIssue.loadFailed);
  });

  test('controlled coach history mirrors athlete assessment and cached window', () async {
    final s = Fixture().assistant;
    final source = s.athletes as DemoAssistantAthletes;
    final a = s.athleteAnalysis!;
    final ids = source.assignedIds(s.scope).toList();
    final first = (await a.member(ids.first)).data!;
    expect(identical(first, (await a.member(ids.first)).data), isTrue);
    final raw = await source.readMember(s.scope, ids.first, (c) async => (
      trend: c.strength(c.firstId, 30).trend.name,
      load: c.report!.training.last28.current.volumeKg,
      goal: (await c.forecast(c.firstId, 30)).goal!.remainingKg,
    ));
    Map<String, Object> value(AthleteSignal signal) =>
        first.findings.firstWhere((f) => f.signal == signal).metrics;
    expect(value(AthleteSignal.strength)['trend'], raw.trend);
    expect(value(AthleteSignal.trainingLoad)['volumeKg'], raw.load);
    expect(value(AthleteSignal.goal)['remainingKg'], raw.goal);
    final roster = (await a.roster()).data!;
    expect(roster.groups[AthleteGroup.progressing], contains(ids[0]));
    expect(roster.groups[AthleteGroup.possiblePlateau], contains(ids[2]));
    expect(roster.groups[AthleteGroup.insufficientData], contains(ids[3]));
    expect(roster.groups[AthleteGroup.attendanceDown], contains(ids[4]));
    expect(first.findings.map((f) => f.recommendation.code),
        everyElement(startsWith('coach.athlete.review.')));
    expect(first.findings.firstWhere((f) => f.signal == AthleteSignal.fatigue).coverage,
        AssistantCoverage.missing);
  });

  test('shared inventory, repeated faults, overdue work and current alerts', () async {
    final rig = Rig(reports: [fault(20), fault(12), fault(2, resolved: false)])..populate();
    expect(rig.store.seedMaintenance(service(3, planned: true), now), isTrue);
    final f = Fixture(input: rig);
    final m = (await f.assistant.machineAnalysis!.machine('m')).data!;
    expect(f.controller.store, same(rig.store));
    expect(m.openFaultIds, contains('f2'));
    expect(m.recurrences, isNotEmpty);
    expect(m.overdueIds, contains('s3'));
    expect(rig.inventory.getMachine('m')!.status, active);
    final engine = CoachRecommendationEngine(f.assistant.scope, now)
      ..machine(m)..machine(m);
    final items = engine.ranked();
    expect(items.first.priority, ReviewPriority.urgentTechnical);
    expect(items.first.reason, 'openFault');
    expect(items.first.kind, EvidenceKind.observed);
    expect(items.map((i) => i.id).toSet(), hasLength(items.length));
    expect(items.where((i) => i.kind == EvidenceKind.forecast), isEmpty);
    expect(rig.faults.advance(rig.faults.faults.singleWhere((r) => r.id == 'f2')), isTrue);
    expect(rig.faults.advance(rig.faults.faults.singleWhere((r) => r.id == 'f2')), isTrue);
    expect((await f.assistant.machineAnalysis!.machine('m')).data!.openFaultIds, isEmpty);
  });

  test('planned maintenance, recorded currency and scenario match upstream', () async {
    final rig = Rig()..populate();
    rig.store.seedMaintenance(service(9, cost: 500), now);
    rig.store.seedMaintenance(service(-2, planned: true), now);
    final f = Fixture(input: rig);
    final m = (await f.assistant.machineAnalysis!.machine('m')).data!;
    expect(m.nextPlannedAt, ago(-2));
    expect(m.groups, contains(MachineGroup.upcoming));
    expect(m.recordedCosts['TRY'], 500);
    final forecast = f.controller.find('m')!.forecast;
    for (final period in RiskPeriod.values) {
      final point = m.outlook[period]!;
      expect(point.baseline, forecast.series[RiskScenario.current]![period.days - 1].score?.value);
      expect(point.maintenanceDone,
          forecast.series[RiskScenario.maintenanceDone]![period.days - 1].score?.value);
    }
    expect(m.indicator, isNotNull);
    expect(rig.store.cancelMaintenance('s-2', asOf: now), isTrue);
    expect((await f.assistant.machineAnalysis!.machine('m')).data!.scheduled, isEmpty);
  });

  test('capacity samples, forecast and inventory invalidation', () async {
    final f = Fixture();
    final api = f.assistant.capacityAnalysis!;
    final data = (await api.analyze()).data!;
    expect(data.current!.people, 68);
    expect(data.current!.ratio, .68);
    expect(data.today!.peakHours, isNotEmpty);
    expect(data.tomorrow!.points, hasLength(8));
    expect(data.occupied! + data.available!, 1);
    expect(data.unavailable, 1);
    expect(data.coachSupportSlots.any((s) =>
        s.reducedCapacityGroups.contains('koşu bandı')), isTrue);
    expect((await api.analyze()).data!.equipment, same(data.equipment));
    expect(f.rig.inventory.updateMachine(machine(id: 'TR-003', name: 'Koşu Bandı')), isTrue);
    expect((await api.analyze()).data!.unavailable, 0);
  });

  test('daily briefing retains gaps and linked evidence across categories', () async {
    final s = Fixture().assistant;
    final report = await s.briefing.today();
    expect(report.sources[BriefingSource.programEquipment], AssistantCoverage.unavailable);
    expect(report.gaps, isNotEmpty);
    expect(report.openFaults.single.target.machineId, 'TR-003');
    expect(report.membersToReview, contains('member_005'));
    expect(report.category(RecommendationCategory.capacity), isNotEmpty);
    expect(report.recommendations.every((r) => r.evidence.isNotEmpty), isTrue);
    AppSession.shared.end();
    expect(() => report.recommendations, throwsStateError);
  });
}
