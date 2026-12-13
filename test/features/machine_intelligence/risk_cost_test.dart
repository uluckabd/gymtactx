import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_usage_analysis.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_risk_config.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_risk_assessment.dart';
import 'package:gymtactx/features/machine_intelligence/model/gym_machine_economic_summary.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_maintenance_policy.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_analysis_service.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_risk_engine.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_risk_scorer.dart';
import 'fixtures.dart';

void main() {
  final engine = RuleBasedMachineRiskEngine();
  final serviceLayer = MachineAnalysisService(engine: engine);

  test('newly scheduled work and later fault updates cannot enter a past assessment', () async {
    final r = Rig(reports: [fault(2, resolved: false)])..populate();
    addTearDown(r.dispose);
    final cutoff = ago(2).add(const Duration(hours: 1));
    final history = snapshot(faults: [fault(2)]);
    final result = engine.prepare(machine(), history, cutoff, const []);
    expect(result.plan.faults.events, isEmpty);
    expect(result.plan.faults.total, isNull);
    expect(result.plan.faults.gaps, isNotEmpty);
    expect(r.store.planMaintenance(service(-2, planned: true), asOf: now), isTrue);
    final before = engine.prepare(machine(), await r.load(), ago(1), const []);
    expect(before.plan.records, isEmpty);
    expect(before.plan.nextPlannedAt, isNull);
    expect(before.evidence.inconsistencies, 0);
  });

  test('invalid external indicators rejected at the model boundary', () {
    for (final value in [-1.0, 101.0, double.infinity, double.nan]) {
      expect(() => MachineRiskScore(value: value, level: MachineRiskLevel.low,
          quality: RiskDataQuality.adequate, factors: {}, gaps: {}, actions: {}),
          throwsArgumentError);
    }
  });

  test('factor groups spend one budget and missing inputs remain unknown', () {
    final config = MachineRiskConfig();
    expect(config.weights.values.reduce((a,b) => a+b), 100);
    final score = MachineRiskScorer(config).evaluate({
      RiskFactor.usage7: 8, RiskFactor.usage30: 9,
      RiskFactor.cumulativeHours: 3000, RiskFactor.repeatedCategory: 6,
    }, {}, blocked: false, openFault: false);
    expect(score.value, closeTo(100, 1e-8));
    expect(score.factors[RiskFactor.usage30]!.points, 0);
    expect(score.factors[RiskFactor.mtbfHours]!.points, isNull);
    expect(score.actions, contains(RiskAction.inspectRecurringFaults));
    expect(score.factors.clear, throwsUnsupportedError);
  });

  for (final period in RiskPeriod.values) {
    test('daily ${period.days} day forecasts are deterministic, bounded and immutable', () async {
      final r = Rig()..populate();
      addTearDown(r.dispose);
      r.store.seedMaintenance(service(-2, planned: true), now);
      final before = await r.load();
      Future<MachineRiskForecast> run() => engine.forecast(store: r.store,
          machineId: 'm', asOf: now, period: period);
      final a = await run();
      final b = await run();
      expect(a.assessment.method, RiskMethod.weightedRules);
      expect(a.assessment.score.value, inInclusiveRange(0, 100));
      expect(a.assessment.score.value, b.assessment.score.value);
      expect(a.assessment.score.factors.values.fold<double>(0,
          (sum, factor) => sum + (factor.points ?? 0)), closeTo(a.assessment.score.value!, 1e-8));
      for (final scenario in RiskScenario.values) {
        final points = a.series[scenario]!;
        expect(points.length, period.days);
        for (var i = 0; i < period.days; i++) {
          expect(points[i].date, ago(-i - 1));
          expect(points[i].score!.value, inInclusiveRange(0, 100));
          expect(points[i].score!.value, b.series[scenario]![i].score!.value);
        }
        expect(points.clear, throwsUnsupportedError);
      }
      Duration first(RiskScenario key) => a.series[key]!.first.expectedUsage!;
      expect(first(RiskScenario.increased), greaterThan(first(RiskScenario.current)));
      expect(first(RiskScenario.decreased), lessThan(first(RiskScenario.current)));
      expect(a.series[RiskScenario.maintenanceDone]![1].events.map((e) => e.kind),
          contains(RiskEventKind.assumedCompletion));
      expect(a.series[RiskScenario.maintenanceDelayed]![1].events.map((e) => e.kind),
          contains(RiskEventKind.assumedDelay));
      expect((await r.load()).maintenanceRecords.single, same(before.maintenanceRecords.single));
      expect(a.history.every((p) => p.score == null), isTrue);
    });
  }

  test('controlled usage, recurrence, completed service and overdue limits', () {
    MachineRiskScore score(int hours) => engine.assessSnapshot(
        machine: machine(), asOf: now, history: snapshot(
          uses: [for (var d = 1; d <= 90; d++) use(d, hours: d <= 30 ? hours : 2)],
          faults: [fault(12), fault(2)], services: [service(10), service(4, planned: true)],
        ), policies: [MachineMaintenancePolicy(gymId: gym, machineId: 'm',
            isDemo: true, source: MaintenancePolicySource.demo,
            usageLimit: const Duration(hours: 60))]).score;
    final high = score(6);
    expect(high.value, greaterThan(score(2).value!));
    expect(score(1).value, lessThan(score(2).value!));
    expect(high.factors[RiskFactor.usageGrowth]!.value, 2);
    expect(high.factors[RiskFactor.limitRatio]!.value, 1);
    expect(high.factors[RiskFactor.overdueDays]!.value, 4);
    expect(high.factors[RiskFactor.repeatsAfterService]!.value, 1);
    expect(high.factors[RiskFactor.repeatedCategory]!.value, 1);
  });

  test('no data is not low risk, unavailable equipment needs release', () async {
    final r = Rig(machines: [machine(status: broken), machine(id: 'n')])..populate();
    addTearDown(r.dispose);
    final result = await serviceLayer.summarize(store: r.store, asOf: now);
    final blocked = result.machines.first;
    expect(blocked.forecast.series.values.expand((s) => s).every((p) =>
        p.requiresRelease && p.score == null && p.expectedUsage == null), isTrue);
    expect(result.machines.last.risk.score.value, isNull);
    expect(result.risk.counts[MachineRiskLevel.insufficient], 1);
    expect(result.risk.technicalReview.single.machineId, 'm');
    expect(r.inventory.getMachine('m')!.isFaulty, isTrue);
  });

  test('archive accepts only matching scope and past days, future reports excluded', () async {
    final r = Rig(reports: [fault(-2)])..populate();
    addTearDown(r.dispose);
    final old = engine.assessSnapshot(machine: machine(), history: await r.load(), asOf: ago(2));
    final future = engine.assessSnapshot(machine: machine(), history: await r.load(), asOf: ago(-3));
    final result = await engine.forecast(store: r.store, machineId: 'm',
        asOf: now, period: RiskPeriod.days7, archive: [old, future]);
    expect(result.history.where((p) => p.score != null).single.score, same(old.score));
    expect(result.assessment.score.factors[RiskFactor.reportsPerMonth]!.value, 0);
    final foreign = Rig(machines: [machine(id: 'n')]);
    addTearDown(foreign.dispose);
    await expectLater(engine.forecast(store: foreign.store, machineId: 'n',
        asOf: now, period: RiskPeriod.days7, archive: [old]), throwsArgumentError);
  });

  test('recorded totals, usage costs, parts and forecast reservations', () async {
    final r = Rig()..populate();
    addTearDown(r.dispose);
    for (final d in [75, 45, 15]) {
      r.store.seedMaintenance(service(d, cost: 120, partsCost: 20, parts: ['Kayış']), now);
    }
    r.store.seedMaintenance(service(-15, cost: 150, planned: true), now);
    final result = await serviceLayer.analyze(store: r.store, machineId: 'm', asOf: now);
    final cost = result.costs.currencies['TRY']!;
    expect(cost.total, 360);
    expect(cost.yearly[2026], 360);
    expect(cost.monthlyTotals.length, 3);
    expect(cost.parts, 60);
    expect(cost.average, 120);
    expect(cost.perHour, 2);
    expect(cost.perSession, 4);
    expect(cost.scenarios.length, 15);
    final thirty = cost.scenarios.first;
    expect(thirty.knownPlanned, 150);
    expect(thirty.projected, 0);
    expect(cost.scenarios[1].projected, 240);
    expect(cost.scenarios[2].estimated, hasLength(5));
    expect(cost.scenarios.last.planned.single.date, ago(-22));
    expect(cost.scenarios.clear, throwsUnsupportedError);
  });

  test('mixed currencies and missing bills stay separate, zero usage is safe', () async {
    final r = Rig(machines: [machine(), machine(id: 'n')])..populate();
    addTearDown(r.dispose);
    r.store.setDemoCoverage('n', MachineTimeRange(ago(90), now));
    for (final bill in [service(10, cost: 120), service(15, cost: 30, currency: 'usd'),
        service(30), service(11, mid: 'n', cost: 80)]) {
      r.store.seedMaintenance(bill, now);
    }
    final gymResult = await serviceLayer.summarize(store: r.store, asOf: now);
    expect(gymResult.totals, {'TRY': 200, 'USD': 30});
    expect(gymResult.missingCosts.single.machineId, 'm');
    expect(gymResult.availability, 1);
    expect(gymResult.utilization, isNull);
    expect(gymResult.rank(MachineComparison.usageHours).first.value, 180);
    expect(gymResult.rank(MachineComparison.recordedCost, currency: 'TRY').single.machineId, 'n');
    expect(() => gymResult.rank(MachineComparison.costPerHour), throwsArgumentError);
    for (final item in gymResult.machines) {
      final cost = item.costs.currencies['TRY']!;
      expect(cost.perHour, isNull);
      expect(cost.perSession, isNull);
      expect(cost.scenarios.first.projected, isNull);
    }
  });
}
