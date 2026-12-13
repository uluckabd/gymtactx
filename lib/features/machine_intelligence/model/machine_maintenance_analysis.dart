import '../../gym_inventory/model/gym_machine.dart';
import 'machine_fault_analysis.dart';
import 'machine_maintenance_policy.dart';
import 'machine_maintenance_record.dart';
import 'machine_usage_analysis.dart';

enum MaintenancePriority {
  insufficientData, normal, upcoming, priorityReview, overdue, awaitingIntervention,
}

enum MaintenanceReason {
  faulty, inMaintenance, openFault, overdue, scheduled, upcoming, risingUsage,
  recurringFault, calendar, usageTime, usageCount, condition, recurrence,
  insufficientHistory, noPolicy, nextService, limitReached,
}

enum MaintenanceCalendarPeriod {
  today(1), next7Days(7), next15Days(15), next30Days(30), next90Days(90);
  const MaintenanceCalendarPeriod(this.days);
  final int days;
}

typedef MaintenanceProjection = ({
  DateTime? timeLimitAt,
  DateTime? countLimitAt,
  DateTime? earliest,
});

typedef MaintenanceProgress = ({
  DateTime? baseline,
  Duration? used,
  int? sessions,
  Duration? remainingTime,
  int? remainingSessions,
  double? timeRatio,
  double? countRatio,
});

typedef MaintenanceCalendarEntry = ({
  String gymId,
  String machineId,
  String machineName,
  bool isDemo,
  String? recordId,
  MachineMaintenanceType type,
  MachineMaintenanceStatus? status,
  DateTime? plannedAt,
  DateTime? estimatedAt,
  DateTime? recommendedAt,
  DateTime? completedAt,
  MaintenancePriority priority,
  Set<MaintenanceReason> reasons,
});

class MachineMaintenanceAnalysis {
  MachineMaintenanceAnalysis({
    required this.machine,
    required this.asOf,
    required this.faults,
    required this.usageAfterMaintenance,
    required this.progress,
    required this.nextPlannedAt,
    required this.recommendedAt,
    required this.overdueBy,
    required this.priority,
    required this.sufficientData,
    required this.gymUtcOffset,
    required Iterable<MachineMaintenanceRecord> records,
    required Map<MaintenanceCriterion, MachineMaintenancePolicy> policies,
    required Map<MaintenanceCriterion, DateTime> dueDates,
    required Map<MaintenanceScenario, MaintenanceProjection> projections,
    required Set<MaintenanceReason> reasons,
  }) : records = List.unmodifiable(records),
       policies = Map.unmodifiable(policies),
       dueDates = Map.unmodifiable(dueDates),
       projections = Map.unmodifiable(projections),
       reasons = Set.unmodifiable(reasons);

  final GymMachine machine;
  final DateTime asOf;
  final Duration? gymUtcOffset;
  final MachineFaultAnalysis faults;
  final MachineUsageAnalysis? usageAfterMaintenance;
  final List<MachineMaintenanceRecord> records;
  final Map<MaintenanceCriterion, MachineMaintenancePolicy> policies;
  final Map<MaintenanceCriterion, DateTime> dueDates;
  final Map<MaintenanceScenario, MaintenanceProjection> projections;
  final MaintenanceProgress progress;
  final DateTime? nextPlannedAt;
  final DateTime? recommendedAt;
  final Duration? overdueBy;
  final MaintenancePriority priority;
  final bool sufficientData;
  final Set<MaintenanceReason> reasons;

  Duration? get untilPlanned => nextPlannedAt == null ? null :
      nextPlannedAt!.isBefore(asOf) ? Duration.zero : nextPlannedAt!.difference(asOf);
  int? get total => records.isEmpty ? null : records.length;
  int? get completedCount => total == null ? null : completed.length;
  int? get plannedCount => total == null ? null : records.where(
    (r) => r.status == MachineMaintenanceStatus.scheduled,
  ).length;
  int? get overdueCount => total == null ? null :
      records.where((r) => r.isOverdue(asOf)).length;

  late final List<MachineMaintenanceRecord> completed = List.unmodifiable(
    records.where((r) => r.isCompleted).toList()
      ..sort((a, b) => a.completedAt!.compareTo(b.completedAt!)),
  );
  DateTime? get lastCompletedAt => completed.lastOrNull?.completedAt;
  Duration? get sinceMaintenance => lastCompletedAt == null ? null :
      asOf.difference(lastCompletedAt!);
  late final List<Duration> intervals = List.unmodifiable([
    for (var i = 1; i < completed.length; i++)
      completed[i].completedAt!.difference(completed[i - 1].completedAt!),
  ]);
  Duration? get meanInterval => intervals.isEmpty ? null :
      intervals.reduce((a, b) => a + b) ~/ intervals.length;
  /// Mean absolute deviation from the mean completed-service interval.
  late final Duration? intervalDeviation = _deviation();
  Duration? _deviation() {
    if (intervals.length < 2) return null;
    final mean = meanInterval!;
    return intervals.map((d) => (d - mean).abs()).reduce((a, b) => a + b)
        ~/ intervals.length;
  }

  late final Map<MachineMaintenanceType, int> byType =
      _counts(completed.map((record) => record.type));
  late final Map<MachineMaintenanceType, int> allByType =
      _counts(records.map((record) => record.type));
  late final Map<({int year, int month}), int> monthly = _counts(
    completed.map((record) {
      final date = local(record.completedAt!);
      return (year: date.year, month: date.month);
    }),
  );

  DateTime local(DateTime date) => gymUtcOffset == null
      ? date.toLocal() : date.toUtc().add(gymUtcOffset!);

  late final List<({DateTime at, String part, String recordId})> parts =
      List.unmodifiable([
        for (final record in completed)
          for (final part in record.replacedParts)
            (at: record.completedAt!, part: part.trim(), recordId: record.id),
      ]);

  late final Map<String, int> partCounts = _counts(parts.map(
    (item) => item.part.replaceAll('İ', 'i').replaceAll('I', 'ı')
        .toLowerCase().replaceAll(RegExp(r'\s+'), ' '),
  ));

  List<String> get mostReplaced {
    if (partCounts.isEmpty) return const [];
    final peak = partCounts.values.reduce((a, b) => a > b ? a : b);
    return List.unmodifiable(partCounts.keys.where((key) => partCounts[key] == peak));
  }

  late final List<MachineFaultEvent> postMaintenanceFaults = List.unmodifiable(
    faults.events.where((event) => event.lastMaintenance != null),
  );

  late final List<MachineFaultEvent> recurringAfterMaintenance = List.unmodifiable(
    postMaintenanceFaults.where((event) => event.repeatedAfterMaintenance),
  );

  /// Excludes partially observed days from the intensity series.
  late final List<MachineUsageBucket> postMaintenanceIntensity = List.unmodifiable(
    usageAfterMaintenance?.daily.where(
      (day) => day.coverage == MachineUsageCoverage.complete,
    ) ?? const <MachineUsageBucket>[],
  );

  Map<T, int> _counts<T>(Iterable<T> values) {
    final result = <T, int>{};
    for (final value in values) {
      result.update(value, (count) => count + 1, ifAbsent: () => 1);
    }
    return Map.unmodifiable(result);
  }
}
