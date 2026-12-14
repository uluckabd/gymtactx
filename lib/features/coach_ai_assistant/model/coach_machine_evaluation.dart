import '../../gym_inventory/widget/gym_machine_status.dart';
import '../../machine_intelligence/model/gym_machine_economic_summary.dart';
import '../../machine_intelligence/model/machine_economic_analysis.dart';
import '../../machine_intelligence/model/machine_fault_analysis.dart';
import '../../machine_intelligence/model/machine_maintenance_analysis.dart';
import '../../machine_intelligence/model/machine_risk_assessment.dart';
import '../../machine_intelligence/model/machine_usage_analysis.dart';
import 'coach_assistant_context.dart';
import 'coach_assistant_response.dart';

enum MachineGroup {
  active, faulty, underMaintenance, openFault, priorityReview, upcoming,
  overdue, risingIndicator, projectedRise, recurringFaults, highDowntime,
  insufficientData,
}

enum TechnicalPriority { routine, review, priority, awaitingIntervention }

typedef IndicatorOutlook = ({
  DateTime date,
  double? baseline,
  double? changeFromNow,
  double? maintenanceDone,
  double? changeAgainstBaseline,
  double? maintenanceDelayed,
  RiskDataQuality quality,
  bool requiresRelease,
});

typedef StatusTransition = ({
  String id,
  DateTime at,
  GymMachineStatus from,
  GymMachineStatus to,
});

typedef MachineEvaluation = ({
  CoachAssistantScope scope,
  String machineId,
  DateTime asOf,
  GymMachineStatus status,
  Set<MachineGroup> groups,
  TechnicalPriority priority,
  AssistantCoverage coverage,
  List<StatusTransition> transitions,
  Duration? usage,
  int? intenseDays,
  double? utilization,
  MachineUsageTrend usageTrend,
  MachinePerformance performance,
  double? availability,
  Duration? downtime,
  FaultFrequency frequency,
  List<String> openFaultIds,
  List<({String id, DateTime at, String category})> faultHistory,
  List<({String category, int repeats, int afterService})> recurrences,
  MaintenancePriority maintenancePriority,
  DateTime? recommendedAt,
  DateTime? nextPlannedAt,
  List<AssistantMaintenance> scheduled,
  Set<String> overdueIds,
  Set<String> serviceRecordIds,
  Map<String, double> recordedCosts,
  Set<String> costRecordIds,
  double? indicator,
  RiskDataQuality quality,
  DateTime? previousAt,
  double? observedChange,
  Map<RiskPeriod, IndicatorOutlook> outlook,
  Set<String> reasons,
  Set<RiskAction> actions,
});

extension MachineEvaluationResponse on MachineEvaluation {
  CoachAssistantResponse response() {
    scope.check();
    final context = <String, Object>{
      'machineId': machineId,
      'status': status.name,
      'priority': priority.name,
      'coverage': coverage.name,
      'quality': quality.name,
      if (indicator != null) 'indicator': indicator!,
      if (observedChange != null) 'observedChange': observedChange!,
      if (previousAt != null) 'previousAt': previousAt!,
      if (recommendedAt != null) 'recommendedAt': recommendedAt!,
      if (nextPlannedAt != null) 'nextPlannedAt': nextPlannedAt!,
      if (downtime != null) 'downtimeMinutes': downtime!.inMinutes,
      if (frequency.current case final count?) 'faultCount': count,
      'openFaultCount': openFaultIds.length,
      'recurringCategories': recurrences.length,
      'overdueCount': overdueIds.length,
      'maintenancePriority': maintenancePriority.name,
      'reasons': List.unmodifiable(reasons),
      'groups': List.unmodifiable(groups.map((g) => g.name)),
    };
    return CoachAssistantResponse(
      id: 'machine-${scope.generation}-$machineId-${asOf.microsecondsSinceEpoch}',
      type: AssistantResponseType.recommendation,
      category: AssistantCategory.machine,
      scope: scope,
      analyzedAt: asOf,
      coverage: coverage,
      issue: coverage == AssistantCoverage.sufficient ? null : AssistantIssue.incomplete,
      summary: AssistantText('coach.machine.status', context),
      findings: [
        for (final entry in outlook.entries)
          AssistantText('coach.machine.indicatorScenario', {
            'machineId': machineId,
            'days': entry.key.days,
            'quality': entry.value.quality.name,
            'requiresRelease': entry.value.requiresRelease,
            if (entry.value.baseline case final value?) 'indicator': value,
            if (entry.value.changeFromNow case final delta?) 'changeFromNow': delta,
            if (entry.value.maintenanceDone case final value?) 'maintenanceDone': value,
            if (entry.value.changeAgainstBaseline case final delta?)
              'changeAgainstBaseline': delta,
            if (entry.value.maintenanceDelayed case final value?)
              'maintenanceDelayed': value,
          }),
      ],
      recommendations: [
        AssistantText('coach.machine.review.${priority.name}', context),
        for (final action in actions)
          AssistantText('coach.machine.action.${action.name}', context),
      ],
      sources: [
        for (final id in {
          machineId, ...openFaultIds, ...overdueIds, ...costRecordIds,
          ...serviceRecordIds,
          for (final r in scheduled) r.id,
          for (final fault in faultHistory) fault.id,
        }) (source: AssistantCategory.machine, recordId: id),
      ],
    );
  }
}

final class CoachMachineOverview {
  CoachMachineOverview({
    required this.scope,
    required this.period,
    required Map<String, MachineEvaluation> machines,
    required this.recordedTotals,
    required this.periodTotals,
    required this.usageRanking,
    required this.downtimeRanking,
    required this.faultRanking,
    required this.costRankings,
  }) : _machines = Map.unmodifiable(machines);

  final CoachAssistantScope scope;
  final MachineTimeRange period;
  final Map<String, MachineEvaluation> _machines;
  final Map<String, double> recordedTotals, periodTotals;
  final List<MachineComparisonPoint> usageRanking, downtimeRanking, faultRanking;
  final Map<String, List<MachineComparisonPoint>> costRankings;

  Map<String, MachineEvaluation> get machines {
    scope.check();
    return _machines;
  }

  Iterable<String> ids(MachineGroup group) =>
      machines.values.where((m) => m.groups.contains(group)).map((m) => m.machineId);
}
