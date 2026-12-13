import 'machine_cost_analysis.dart';
import 'machine_fault_analysis.dart';
import 'machine_maintenance_analysis.dart';
import 'machine_risk_assessment.dart';
import 'machine_usage_analysis.dart';

enum MachinePerformance {
  insufficient, regularIntensive, lowUsage, highCost, frequentDowntime,
  recurringFaults, priorityReview, normal, technicalReview,
}

enum MachineReviewReason {
  regularIntensive, lowUsage, highCost, repeatedHighCost, frequentDowntime,
  longOutage, decliningUsage, recurringFaults, recurrenceAfterService,
  expectedLifeReached,
}

typedef RenewalComparison = ({
  Duration? age,
  Duration? expectedLife,
  double? lifeRatio,
  String? currency,
  double? purchaseCost,
  double? replacementCost,
  double? recordedToPurchase,
  double? recordedToReplacement,
});

class MachineEconomicAnalysis {
  MachineEconomicAnalysis({
    required this.maintenance,
    required this.faults,
    required this.forecast,
    required this.costs,
    required this.profile,
    required this.performance,
    required this.renewal,
    required Set<MachineReviewReason> reasons,
  }) : reasons = Set.unmodifiable(reasons);

  final MachineMaintenanceAnalysis maintenance;
  final MachineFaultAnalysis faults;
  final MachineRiskForecast forecast;
  final MachineCostAnalysis costs;
  final MachineEconomicProfile? profile;
  final MachinePerformance performance;
  final RenewalComparison renewal;
  final Set<MachineReviewReason> reasons;

  MachineUsageAnalysis get usage => faults.usage;
  MachineRiskAssessment get risk => forecast.assessment;
  String get machineId => usage.machineId;
  String get gymId => usage.gymId;
  bool get isDemo => usage.isDemo;
  double? get availability => faults.downtime.availability;
  double? get downtimeRatio => availability == null ? null : 1 - availability!;
  double? get utilization => usage.utilization;
  Duration? get availableWorkingTime => usage.availableCapacity;
  bool get reviewRecommended => reasons.any((reason) =>
      reason != MachineReviewReason.regularIntensive &&
      reason != MachineReviewReason.lowUsage &&
      reason != MachineReviewReason.decliningUsage);
}
