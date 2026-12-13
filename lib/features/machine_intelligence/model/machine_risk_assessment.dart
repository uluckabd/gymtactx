import '../../gym_inventory/widget/gym_machine_status.dart';

enum MachineRiskLevel { insufficient, low, moderate, high, critical }
enum RiskDataQuality { insufficient, limited, adequate }
enum RiskMethod { weightedRules, backend }
enum RiskScenario { current, increased, decreased, maintenanceDone, maintenanceDelayed }
enum RiskPeriod {
  days7(7), days15(15), days30(30);
  const RiskPeriod(this.days);
  final int days;
}
enum RiskPointKind { historical, current, projected }
enum RiskAction { collectHistory, monitor, reviewUsage, reviewMaintenance,
  inspectRecurringFaults, technicalReview, requireAuthorizedRelease }
enum RiskGap { shortHistory, fewSessions, missingUsage, missingFaults,
  missingMaintenance, missingStatus, stale, inconsistent, fewFactors }
enum RiskEventKind { faultReport, maintenanceCompleted, maintenancePlanned,
  assumedCompletion, assumedDelay, conditionalRelease }
enum RiskFactor {
  usage7, usage30, usage90, usageGrowth, cumulativeHours, longSessionRate,
  hoursSinceService, reportsPerMonth, repeatedCategory, operatingInterval,
  repeatsAfterService, reportGrowth, overdueDays, limitRatio, serviceAge,
  irregularity, repeatedParts, downtimeRatio, availability, resolutionHours,
  mtbfHours, mttrHours,
}

typedef RiskEvent = ({DateTime date, RiskEventKind kind, String? id});
typedef RiskContribution = ({
  double? value,
  double threshold,
  double normalizedWeight,
  double? points,
});
typedef RiskEvidence = ({
  Duration usageCoverage,
  Duration faultCoverage,
  Duration statusCoverage,
  Duration? dataAge,
  int sessions,
  int completedServices,
  int inconsistencies,
});

/// Factor, action and gap enums are localization keys. Values remain numeric.
class MachineRiskScore {
  MachineRiskScore({
    required this.value,
    required this.level,
    required this.quality,
    required Map<RiskFactor, RiskContribution> factors,
    required Set<RiskGap> gaps,
    required Set<RiskAction> actions,
  }) : factors = Map.unmodifiable(factors),
       gaps = Set.unmodifiable(gaps),
       actions = Set.unmodifiable(actions) {
    if ((value != null && (!value!.isFinite || value! < 0 || value! > 100)) ||
        (value == null) != (level == MachineRiskLevel.insufficient) ||
        (value == null) != (quality == RiskDataQuality.insufficient)) {
      throw ArgumentError('Invalid risk indicator.');
    }
  }

  final double? value;
  final MachineRiskLevel level;
  final RiskDataQuality quality;
  final Map<RiskFactor, RiskContribution> factors;
  final Set<RiskGap> gaps;
  final Set<RiskAction> actions;
}

class MachineRiskAssessment {
  MachineRiskAssessment({
    required this.machineId,
    required this.gymId,
    required this.isDemo,
    required this.asOf,
    required this.status,
    required this.score,
    required this.evidence,
    required this.method,
    required this.version,
    required this.openFault,
    required this.awaitingRelease,
    required this.upcoming,
    required this.overdue,
    required Iterable<RiskEvent> events,
  }) : events = List.unmodifiable(events);

  final String machineId;
  final String gymId;
  final bool isDemo;
  final DateTime asOf;
  final GymMachineStatus status;
  final MachineRiskScore score;
  final RiskEvidence evidence;
  final RiskMethod method;
  final String version;
  final bool openFault;
  final bool awaitingRelease;
  final bool upcoming;
  final bool overdue;
  final List<RiskEvent> events;
}

class MachineRiskPoint {
  MachineRiskPoint({
    required this.date,
    required this.kind,
    required this.score,
    required Iterable<RiskEvent> events,
    this.scenario,
    this.expectedUsage,
    this.requiresRelease = false,
  }) : events = List.unmodifiable(events);

  final DateTime date;
  final RiskPointKind kind;
  final RiskScenario? scenario;
  final MachineRiskScore? score;
  final Duration? expectedUsage;
  final bool requiresRelease;
  final List<RiskEvent> events;
  RiskDataQuality get quality => score?.quality ?? RiskDataQuality.insufficient;
}

class MachineRiskForecast {
  MachineRiskForecast({
    required this.assessment,
    required Iterable<MachineRiskPoint> history,
    required Map<RiskScenario, List<MachineRiskPoint>> series,
  }) : history = List.unmodifiable(history),
       series = Map.unmodifiable({
         for (final entry in series.entries)
           entry.key: List<MachineRiskPoint>.unmodifiable(entry.value),
       });

  final MachineRiskAssessment assessment;
  final List<MachineRiskPoint> history;
  final Map<RiskScenario, List<MachineRiskPoint>> series;
  MachineRiskPoint get today => MachineRiskPoint(
    date: assessment.asOf, kind: RiskPointKind.current,
    score: assessment.score, events: assessment.events,
  );
}
