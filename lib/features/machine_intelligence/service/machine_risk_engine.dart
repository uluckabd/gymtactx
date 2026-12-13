import '../../gym_inventory/model/gym_machine.dart';
import '../data/machine_history_store.dart';
import '../model/gym_machine_risk_summary.dart';
import '../model/machine_history_snapshot.dart';
import '../model/machine_maintenance_analysis.dart';
import '../model/machine_maintenance_policy.dart';
import '../model/machine_risk_assessment.dart';
import '../model/machine_risk_config.dart';
import 'machine_maintenance_planner.dart';
import 'machine_prediction_provider.dart';
import 'machine_risk_inputs.dart';
import 'machine_risk_projection.dart';
import 'machine_risk_scorer.dart';

/// Implementations can delegate a scoped request to a backend.
/// Archived assessments must have been recorded at their own asOf instants.
abstract interface class MachineRiskEngine {
  Future<GymMachineRiskSummary> summarize({
    required MachineHistoryStore store,
    required DateTime asOf,
    Iterable<MachineMaintenancePolicy> policies = const [],
  });

  Future<MachineRiskForecast> forecast({
    required MachineHistoryStore store,
    required String machineId,
    required DateTime asOf,
    required RiskPeriod period,
    Iterable<MachineMaintenancePolicy> policies = const [],
    Iterable<MachineRiskAssessment> archive = const [],
    DateTime? authorizedReleaseAt,
  });
}

class RuleBasedMachineRiskEngine implements MachineRiskEngine, MachinePredictionProvider {
  RuleBasedMachineRiskEngine({
    MachineRiskConfig? config,
    MachineMaintenancePlanner? planner,
  }) : planner = planner ?? MachineMaintenancePlanner(),
       scorer = MachineRiskScorer(config ?? MachineRiskConfig());

  final MachineMaintenancePlanner planner;
  final MachineRiskScorer scorer;

  /// The dashboard needs one assessment per machine, without scenario arrays.
  @override
  Future<GymMachineRiskSummary> summarize({
    required MachineHistoryStore store,
    required DateTime asOf,
    Iterable<MachineMaintenancePolicy> policies = const [],
  }) async {
    if (!store.isCurrent()) throw StateError('Inactive machine scope.');
    final inventory = store.inventory.machines;
    final byMachine = <String, List<MachineMaintenancePolicy>>{};
    for (final policy in policies) {
      if (policy.gymId != store.gymId || policy.isDemo != store.isDemo ||
          store.inventory.getMachine(policy.machineId) == null) {
        throw ArgumentError('Invalid gym policy scope.');
      }
      (byMachine[policy.machineId] ??= []).add(policy);
    }
    final assessments = <MachineRiskAssessment>[];
    for (final machine in inventory) {
      final history = await store.loadHistory(
        gymId: store.gymId, machineId: machine.id, isDemo: store.isDemo,
      );
      if (!store.isCurrent() || !identical(inventory, store.inventory.machines)) {
        throw StateError('Machine inventory or session changed.');
      }
      assessments.add(assessSnapshot(
        machine: machine, history: history, asOf: asOf,
        policies: byMachine[machine.id] ?? const [],
      ));
    }
    return GymMachineRiskSummary(
      gymId: store.gymId, isDemo: store.isDemo, asOf: asOf.toUtc(),
      assessments: assessments,
    );
  }

  MachineRiskInputs prepare(
    GymMachine machine, MachineHistorySnapshot history, DateTime asOf,
    Iterable<MachineMaintenancePolicy> policies,
  ) {
    final plan = planner.analyze(machine, history, asOf: asOf, policies: policies);
    return MachineRiskInputs(plan, history, planner.usageAnalyzer, scorer.config);
  }

  /// Use a contemporaneous inventory, policy and snapshot for historical replay.
  MachineRiskAssessment assessSnapshot({
    required GymMachine machine,
    required MachineHistorySnapshot history,
    required DateTime asOf,
    Iterable<MachineMaintenancePolicy> policies = const [],
  }) => _assess(prepare(machine, history, asOf, policies));

  MachineRiskAssessment _assess(MachineRiskInputs input) {
    final plan = input.plan;
    final machine = plan.machine;
    return MachineRiskAssessment(
      machineId: machine.id, gymId: machine.gymId,
      isDemo: plan.faults.usage.isDemo, asOf: plan.asOf, status: machine.status,
      score: scorer.evaluate(input.values, input.gaps,
          blocked: input.blocked, openFault: input.openFault),
      evidence: input.evidence, method: RiskMethod.weightedRules,
      version: scorer.config.version,
      openFault: input.openFault, awaitingRelease: input.blocked,
      upcoming: plan.reasons.contains(MaintenanceReason.upcoming),
      overdue: plan.overdueBy != null,
      events: input.events.where((event) => !event.date.isAfter(plan.asOf) &&
          event.date.isAfter(plan.asOf.subtract(const Duration(days: 1)))),
    );
  }

  @override
  Future<MachineRiskForecast> forecast({
    required MachineHistoryStore store,
    required String machineId,
    required DateTime asOf,
    required RiskPeriod period,
    Iterable<MachineMaintenancePolicy> policies = const [],
    Iterable<MachineRiskAssessment> archive = const [],
    DateTime? authorizedReleaseAt,
  }) async {
    final history = await store.loadHistory(
      gymId: store.gymId, machineId: machineId, isDemo: store.isDemo,
    );
    final machine = store.inventory.getMachine(machineId);
    if (!store.isCurrent() || machine == null) {
      throw StateError('Inactive machine scope.');
    }
    final result = forecastSnapshot(
      machine: machine, history: history, asOf: asOf, period: period,
      policies: policies, archive: archive, authorizedReleaseAt: authorizedReleaseAt,
    );
    if (!store.isCurrent()) throw StateError('Inactive machine scope.');
    return result.forecast;
  }

  ({MachineMaintenanceAnalysis plan, MachineRiskForecast forecast}) forecastSnapshot({
    required GymMachine machine,
    required MachineHistorySnapshot history,
    required DateTime asOf,
    required RiskPeriod period,
    Iterable<MachineMaintenancePolicy> policies = const [],
    Iterable<MachineRiskAssessment> archive = const [],
    DateTime? authorizedReleaseAt,
  }) {
    final input = prepare(machine, history, asOf, policies);
    final request = MachinePredictionRequest(inputs: input, period: period,
        archive: archive, authorizedReleaseAt: authorizedReleaseAt);
    return (plan: input.plan, forecast: predict(request));
  }

  @override
  MachineRiskForecast predict(MachinePredictionRequest request) {
    final input = request.inputs;
    final asOf = request.asOf;
    final period = request.period;
    final authorizedReleaseAt = request.authorizedReleaseAt;
    final current = _assess(input);
    final prior = <int, MachineRiskAssessment>{};
    DateTime day(DateTime date) {
      final local = input.plan.local(date);
      return DateTime.utc(local.year, local.month, local.day);
    }
    final today = day(asOf);
    for (final item in request.archive) {
      if (item.method != current.method ||
          item.version != current.version) {
        continue;
      }
      final days = today.difference(day(item.asOf)).inDays;
      if (days < 1 || days > period.days) continue;
      final previous = prior[days];
      if (previous == null || previous.asOf.isBefore(item.asOf)) prior[days] = item;
    }
    final projection = MachineRiskProjection(scorer);
    final result = MachineRiskForecast(
      assessment: current,
      history: [
        for (var i = period.days; i > 0; i--)
          MachineRiskPoint(
            date: prior[i]?.asOf ?? current.asOf.subtract(Duration(days: i)),
            kind: RiskPointKind.historical, score: prior[i]?.score,
            events: prior[i]?.events ?? const [],
          ),
      ],
      series: {
        for (final scenario in RiskScenario.values)
          scenario: projection.project(input, current, scenario, period, authorizedReleaseAt),
      },
    );
    return result;
  }
}
