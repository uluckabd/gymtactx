import '../data/machine_history_source.dart';
import '../model/machine_history_snapshot.dart';
import '../model/machine_usage_analysis.dart';
import 'machine_usage_calendar.dart';
import 'machine_usage_intervals.dart';

typedef _UsageIndex = ({
  DateTime cutoff,
  int ignored,
  List<MachineTimeRange> sessions,
  MachineUsageIntervals usage,
  MachineUsageIntervals coverage,
});

class MachineUsageAnalyzer {
  // Weak keys keep a single cut-off per immutable snapshot.
  static final _cache = Expando<_UsageIndex>();

  _UsageIndex _index(MachineHistorySnapshot history, DateTime cutoff) {
    final cached = _cache[history];
    if (cached != null && cached.cutoff == cutoff) return cached;
    final ids = <String>{};
    final times = <(DateTime, DateTime)>{};
    final records = <MachineTimeRange>[];
    var ignored = 0;
    for (final record in history.usageRecords) {
      if (!record.startedAt.isBefore(cutoff)) continue;
      final start = record.startedAt.toUtc();
      final end = record.endedAt.toUtc();
      if (!record.isValid || !ids.add(record.id) || !times.add((start, end))) {
        ignored++;
        continue;
      }
      final range = MachineTimeRange(start, end.isAfter(cutoff) ? cutoff : end);
      records.add(range);
    }
    final usage = MachineUsageIntervals(records);
    final coverage = MachineUsageIntervals(history.usageCoverage);

    return _cache[history] = (
      cutoff: cutoff, ignored: ignored,
      sessions: List<MachineTimeRange>.unmodifiable(records),
      usage: usage, coverage: coverage,
    );
  }

  const MachineUsageAnalyzer({
    this.gymUtcOffset,
    this.intensityThreshold = const Duration(hours: 6),
    this.longSessionThreshold = const Duration(hours: 1),
  });

  final Duration? gymUtcOffset;
  final Duration intensityThreshold;
  final Duration longSessionThreshold;

  Future<MachineUsageAnalysis> load({
    required MachineHistorySource source,
    required String gymId,
    required String machineId,
    required bool isDemo,
    required MachineUsagePeriod period,
    required DateTime asOf,
    MachineTimeRange? custom,
    MachineCapacitySchedule? schedule,
  }) async {
    final history = await source.loadHistory(
      gymId: gymId,
      machineId: machineId,
      isDemo: isDemo,
    );
    if (history.gymId != gymId ||
        history.machineId != machineId ||
        history.isDemo != isDemo) {
      throw StateError('Unexpected machine history scope.');
    }
    return analyze(
      history,
      period: period,
      asOf: asOf,
      custom: custom,
      schedule: schedule,
    );
  }

  MachineUsageAnalysis analyze(
    MachineHistorySnapshot history, {
    required MachineUsagePeriod period,
    required DateTime asOf,
    MachineTimeRange? custom,
    MachineCapacitySchedule? schedule,
  }) => analyzeWithIntervals(
    history, period: period, asOf: asOf, custom: custom, schedule: schedule,
  ).analysis;

  /// Reuse the same deduplicated history for pre-failure windows.
  ({
    MachineUsageAnalysis analysis,
    MachineUsageIntervals usage,
    MachineUsageIntervals coverage,
    List<MachineTimeRange> sessions,
  }) analyzeWithIntervals(
    MachineHistorySnapshot history, {
    required MachineUsagePeriod period,
    required DateTime asOf,
    MachineTimeRange? custom,
    MachineCapacitySchedule? schedule,
  }) {
    if (intensityThreshold <= Duration.zero ||
        longSessionThreshold <= Duration.zero) {
      throw ArgumentError('Usage thresholds must be positive.');
    }

    final calendar = MachineUsageCalendar(gymUtcOffset);
    final window = calendar.window(period, asOf, custom);
    final cutoff = window.end;
    final previousWindow = MachineTimeRange(
      window.start.subtract(window.duration),
      window.start,
    );
    final index = _index(history, cutoff);
    final usage = index.usage;
    final coverage = index.coverage;
    final count = index.sessions.where((s) => s.end.isAfter(window.start)).length;

    MachineUsageBucket summarize(MachineTimeRange range) {
      final covered = coverage.sum(range);
      final amount = usage.sum(range);
      return MachineUsageBucket(
        range,
        covered == Duration.zero && amount == Duration.zero ? null : amount,
        covered,
      );
    }

    final current = summarize(window);
    final previous = summarize(previousWindow);
    final comparison = MachineUsageComparison.between(previous, current);

    DateTime? maintenance;
    for (final record in history.maintenanceRecords) {
      final end = record.completedAt;
      if (!(record.recordedAt?.isAfter(cutoff) ?? false) && record.isCompleted &&
          end != null &&
          !end.isAfter(cutoff) &&
          (maintenance == null || end.isAfter(maintenance))) {
        maintenance = end.toUtc();
      }
    }

    calendar.aggregate(window, usage, coverage);
    final daily = calendar.daily;
    final capacity = schedule == null
        ? null
        : MachineUsageIntervals.capacity(history, schedule, window);
    final last = usage.ranges.lastOrNull;
    final observed = coverage.ranges.firstOrNull;
    final hasHistory =
        last != null || (observed != null && observed.start.isBefore(cutoff));
    final analysis = MachineUsageAnalysis(
      gymId: history.gymId,
      machineId: history.machineId,
      isDemo: history.isDemo,
      current: current,
      comparison: comparison,
      sessionCount: current.usage == null ? null : count,
      cumulativeUsage: hasHistory
          ? usage.ranges.fold<Duration>(
              Duration.zero,
              (sum, range) => sum + range.duration,
            )
          : null,
      sinceLastUse: last == null ? null : cutoff.difference(last.end),
      lastMaintenanceAt: maintenance,
      usageSinceMaintenance: maintenance == null
          ? null
          : summarize(MachineTimeRange(maintenance, cutoff)).usage,
      availableCapacity: capacity?.sum(window),
      usageWithinCapacity: current.usage == null || capacity == null
          ? null
          : usage.intersectionDuration(capacity.ranges),
      ignoredRecords: index.ignored,
      overlappingRecords: usage.overlaps,
      coverageGaps: coverage.gaps(window),
      longSessions: [
        for (final range in usage.within(window))
          if (range.duration >= longSessionThreshold) range,
      ],
      intenseDays: current.usage == null
          ? null
          : daily
                .where(
                  (day) => (day.usage ?? Duration.zero) >= intensityThreshold,
                )
                .length,
      intensityThreshold: intensityThreshold,
      longSessionThreshold: longSessionThreshold,
      hourly: calendar.hourly,
      weekdays: calendar.weekdays,
      daily: daily,
      weekly: calendar.weekly,
      monthly: calendar.monthly,
    );
    return (
      analysis: analysis,
      usage: usage,
      coverage: coverage,
      sessions: index.sessions,
    );
  }
}
