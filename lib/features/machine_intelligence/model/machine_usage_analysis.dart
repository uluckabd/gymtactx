import '../../gym_inventory/widget/gym_machine_status.dart';

enum MachineUsagePeriod {
  today,
  last7Days,
  last15Days,
  last30Days,
  last90Days,
  custom,
}

enum MachineUsageTrend { increasing, decreasing, stable, insufficientData }

enum MachineUsageCoverage { unknown, partial, complete }

/// Absolute instants, inclusive start and exclusive end.
class MachineTimeRange {
  MachineTimeRange(DateTime start, DateTime end)
    : start = start.toUtc(),
      end = end.toUtc() {
    if (this.end.isBefore(this.start)) {
      throw ArgumentError('Range end precedes start.');
    }
  }

  final DateTime start;
  final DateTime end;
  Duration get duration => end.difference(start);

  MachineTimeRange? intersect(MachineTimeRange other) {
    final a = start.isAfter(other.start) ? start : other.start;
    final b = end.isBefore(other.end) ? end : other.end;
    return a.isBefore(b) ? MachineTimeRange(a, b) : null;
  }
}

/// Opening intervals must cover all scheduled openings in the requested period.
/// Supply a starting status only when the transition log is complete.
class MachineCapacitySchedule {
  MachineCapacitySchedule({
    required this.gymId,
    required this.machineId,
    required this.isDemo,
    required this.period,
    required Iterable<MachineTimeRange> openings,
    required this.initialStatus,
  }) : openings = List.unmodifiable(openings);

  final String gymId;
  final String machineId;
  final bool isDemo;
  final MachineTimeRange period;
  final List<MachineTimeRange> openings;
  final GymMachineStatus initialStatus;
}

class MachineUsageBucket {
  const MachineUsageBucket(this.range, this.usage, this.covered);
  final MachineTimeRange range;
  final Duration? usage;
  final Duration covered;

  MachineUsageCoverage get coverage =>
      covered > Duration.zero && covered == range.duration
      ? MachineUsageCoverage.complete
      : usage == null
      ? MachineUsageCoverage.unknown
      : MachineUsageCoverage.partial;
}

class MachineUsageComparison {
  const MachineUsageComparison(this.previous, this.change, this.percentChange);

  factory MachineUsageComparison.between(
    MachineUsageBucket previous,
    MachineUsageBucket current,
  ) {
    final comparable =
        current.coverage == MachineUsageCoverage.complete &&
        previous.coverage == MachineUsageCoverage.complete &&
        previous.range.duration == current.range.duration;
    final delta = comparable ? current.usage! - previous.usage! : null;
    return MachineUsageComparison(
      previous,
      delta,
      delta == null || previous.usage == Duration.zero
          ? null
          : delta.inMicroseconds * 100 / previous.usage!.inMicroseconds,
    );
  }

  final MachineUsageBucket previous;
  final Duration? change;
  final double? percentChange;

  MachineUsageTrend get trend {
    final delta = change;
    if (delta == null) return MachineUsageTrend.insufficientData;
    if (delta == Duration.zero) return MachineUsageTrend.stable;
    return delta.isNegative
        ? MachineUsageTrend.decreasing
        : MachineUsageTrend.increasing;
  }
}

class MachineUsageAnalysis {
  MachineUsageAnalysis({
    required this.gymId,
    required this.machineId,
    required this.isDemo,
    required this.current,
    required this.comparison,
    required this.sessionCount,
    required this.cumulativeUsage,
    required this.sinceLastUse,
    required this.lastMaintenanceAt,
    required this.usageSinceMaintenance,
    required this.availableCapacity,
    required this.usageWithinCapacity,
    required this.ignoredRecords,
    required this.overlappingRecords,
    required List<MachineTimeRange> coverageGaps,
    required List<MachineTimeRange> longSessions,
    required this.intenseDays,
    required this.intensityThreshold,
    required this.longSessionThreshold,
    required List<Duration?> hourly,
    required List<Duration?> weekdays,
    required List<MachineUsageBucket> daily,
    required List<MachineUsageBucket> weekly,
    required List<MachineUsageBucket> monthly,
  }) : coverageGaps = List.unmodifiable(coverageGaps),
       longSessions = List.unmodifiable(longSessions),
       hourly = List.unmodifiable(hourly),
       weekdays = List.unmodifiable(weekdays),
       daily = List.unmodifiable(daily),
       weekly = List.unmodifiable(weekly),
       monthly = List.unmodifiable(monthly);

  final String gymId;
  final String machineId;
  final bool isDemo;
  final MachineUsageBucket current;
  final MachineUsageComparison comparison;
  final int? sessionCount;
  final Duration? cumulativeUsage;
  final Duration? sinceLastUse;
  final DateTime? lastMaintenanceAt;
  final Duration? usageSinceMaintenance;
  final Duration? availableCapacity;
  final Duration? usageWithinCapacity;
  final int ignoredRecords;
  final int overlappingRecords;
  final List<MachineTimeRange> coverageGaps;
  final List<MachineTimeRange> longSessions;
  final int? intenseDays;
  final Duration intensityThreshold;
  final Duration longSessionThreshold;

  /// Hours 0–23 and weekdays Monday–Sunday in gym time.
  final List<Duration?> hourly;
  final List<Duration?> weekdays;
  final List<MachineUsageBucket> daily;
  final List<MachineUsageBucket> weekly;
  final List<MachineUsageBucket> monthly;

  /// Entry i compares daily[i + 1] with daily[i].
  late final List<MachineUsageComparison> dailyTrends = List.unmodifiable([
    for (var i = 1; i < daily.length; i++)
      MachineUsageComparison.between(daily[i - 1], daily[i]),
  ]);

  double? get intenseDayFrequency =>
      current.coverage == MachineUsageCoverage.complete && daily.isNotEmpty
      ? intenseDays! / daily.length
      : null;

  Duration? get totalUsage => current.usage;
  Duration? get averageSession =>
      (sessionCount ?? 0) > 0 ? totalUsage! ~/ sessionCount! : null;

  Duration? get dailyAverage =>
      current.coverage == MachineUsageCoverage.complete
      ? totalUsage! ~/ daily.length
      : null;

  double? get utilization =>
      availableCapacity != null &&
          availableCapacity! > Duration.zero &&
          usageWithinCapacity != null &&
          current.coverage == MachineUsageCoverage.complete
      ? usageWithinCapacity!.inMicroseconds / availableCapacity!.inMicroseconds
      : null;

  List<int> get peakHours => _peaks(hourly, 0);
  List<int> get peakWeekdays => _peaks(weekdays, 1);

  List<int> _peaks(List<Duration?> values, int base) {
    var max = Duration.zero;
    for (final value in values) {
      if (value != null && value > max) max = value;
    }
    return List.unmodifiable([
      if (max > Duration.zero)
        for (var i = 0; i < values.length; i++)
          if (values[i] == max) i + base,
    ]);
  }
}
