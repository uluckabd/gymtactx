import '../../machine_faults/model/machine_fault_status.dart';
import '../data/machine_history_source.dart';
import '../model/machine_fault_analysis.dart';
import '../model/machine_fault_history_entry.dart';
import '../model/machine_history_snapshot.dart';
import '../model/machine_usage_analysis.dart';
import 'machine_downtime_analyzer.dart';
import 'machine_fault_classifier.dart';
import 'machine_usage_analyzer.dart';
import 'machine_usage_intervals.dart';

class MachineFaultAnalyzer {
  const MachineFaultAnalyzer({this.usageAnalyzer = const MachineUsageAnalyzer()});

  final MachineUsageAnalyzer usageAnalyzer;

  Future<MachineFaultAnalysis> load({
    required MachineHistorySource source,
    required String gymId,
    required String machineId,
    required bool isDemo,
    required MachineUsagePeriod period,
    required DateTime asOf,
    MachineTimeRange? custom,
  }) async {
    final history = await source.loadHistory(
      gymId: gymId, machineId: machineId, isDemo: isDemo,
    );
    if (history.gymId != gymId || history.machineId != machineId ||
        history.isDemo != isDemo) {
      throw StateError('Unexpected fault history scope.');
    }
    return analyze(history, period: period, asOf: asOf, custom: custom);
  }

  MachineFaultAnalysis analyze(
    MachineHistorySnapshot history, {
    required MachineUsagePeriod period,
    required DateTime asOf,
    MachineTimeRange? custom,
    MachineCapacitySchedule? schedule,
  }) {
    final data = usageAnalyzer.analyzeWithIntervals(
      history, period: period, asOf: asOf, custom: custom,
      schedule: schedule,
    );
    final usage = data.analysis;
    final window = usage.current.range;
    final cutoff = window.end;
    final coverage = MachineUsageIntervals(history.faultCoverage);
    final downtime = MachineDowntimeAnalyzer(history, window);
    final latest = <String, MachineFaultHistoryEntry>{};
    final unavailableVersions = history.faultRecords.where((e) =>
        e.reportedAt.isBefore(cutoff) && e.fault.updatedAt.isAfter(cutoff)).toList();
    bool complete(MachineTimeRange range) =>
        range.duration > Duration.zero && coverage.sum(range) == range.duration &&
        !unavailableVersions.any((e) => !e.reportedAt.isBefore(range.start) &&
            e.reportedAt.isBefore(range.end) && !latest.containsKey(e.id));
    Duration? operating(DateTime from, DateTime to) {
      if (!from.isBefore(to)) return null;
      final range = MachineTimeRange(from, to);
      return data.coverage.sum(range) == range.duration
          ? data.usage.sum(range) : null;
    }

    var ignored = 0;
    for (final entry in history.faultRecords) {
      if (!entry.reportedAt.isBefore(cutoff) || entry.fault.updatedAt.isAfter(cutoff)) continue;
      if (entry.id.trim().isEmpty ||
          entry.fault.updatedAt.isBefore(entry.reportedAt)) {
        ignored++;
        continue;
      }
      final prior = latest[entry.id];
      if (prior != null) {
        ignored++;
        final old = prior.fault.updatedAt;
        final next = entry.fault.updatedAt;
        if (next.isBefore(old)) continue;
      }
      latest[entry.id] = entry;
    }
    final reports = latest.values.toList()
      ..sort((a, b) => a.reportedAt.compareTo(b.reportedAt));
    final services = [
      for (final record in history.maintenanceRecords)
        if (!(record.recordedAt?.isAfter(cutoff) ?? false) &&
            record.isCompleted && record.completedAt != null &&
            record.completedAt!.isBefore(cutoff))
          record.completedAt!.toUtc(),
    ]..sort();
    final events = <MachineFaultEvent>[];
    final groups = <MachineFaultCategory, List<MachineFaultEvent>>{};
    final previousCounts = <MachineFaultCategory, int>{};
    final lastSeen = <MachineFaultCategory, DateTime>{};
    final failures = <DateTime>{};
    final previous = usage.comparison.previous.range;
    var previousCount = 0;
    var serviceIndex = 0;
    for (final entry in reports) {
      final at = entry.reportedAt.toUtc();
      final category = const MachineFaultClassifier().classify(entry);
      final prior = lastSeen[category];
      lastSeen[category] = at;
      if (at.isBefore(window.start)) {
        if (!at.isBefore(previous.start)) {
          previousCount++;
          previousCounts.update(category, (n) => n + 1, ifAbsent: () => 1);
        }
        continue;
      }
      while (serviceIndex < services.length &&
          services[serviceIndex].isBefore(at)) {
        serviceIndex++;
      }
      final service = serviceIndex == 0 ? null : services[serviceIndex - 1];
      final fault = entry.fault;
      final resolved = fault.resolvedAt;
      final validResolution = entry.resolutionDuration != null &&
          resolved != null && !resolved.isAfter(cutoff) &&
          !resolved.isAfter(fault.updatedAt);
      // A later update cannot establish the earlier workflow stage.
      final status = validResolution ? MachineFaultStatus.resolved
          : fault.isResolved || fault.updatedAt.isAfter(cutoff)
              ? null : fault.status;
      final start = entry.repairStartedAt;
      final end = entry.repairEndedAt;
      final failure = entry.confirmedFailureAt;
      if (failure != null && !failure.isAfter(at) &&
          !failure.isBefore(window.start)) {
        failures.add(failure.toUtc());
      }
      final repair = validResolution && start != null && end != null &&
          !start.isBefore(failure ?? at) && end.isAfter(start) &&
          !end.isAfter(resolved) ? end.difference(start) : null;
      final event = (
        id: entry.id,
        reportedAt: at,
        status: status,
        category: category,
        inferred: entry.category == null && category != MachineFaultCategory.unknown,
        resolution: validResolution ? entry.resolutionDuration : null,
        repair: repair,
        usage7Days: operating(at.subtract(const Duration(days: 7)), at),
        usage30Days: operating(at.subtract(const Duration(days: 30)), at),
        lastMaintenance: service,
        usageAfterMaintenance: service == null ? null : operating(service, at),
        repeatedAfterMaintenance: _specific(category) && service != null &&
            prior != null && prior.isBefore(service),
      );
      events.add(event);
      (groups[category] ??= []).add(event);
    }

    final full = complete(window);
    final priorFull = complete(previous);
    FaultFrequency frequency(int count, int before) {
      final change = full && priorFull ? count - before : null;
      return (
        current: full || count > 0 ? count : null,
        previous: priorFull || before > 0 ? before : null,
        change: change,
        percentChange: change == null || before == 0 ? null : 100 * change / before,
        trend: change == null ? MachineFaultTrend.insufficientData
            : change > 0 ? MachineFaultTrend.increasing
            : change < 0 ? MachineFaultTrend.decreasing : MachineFaultTrend.stable,
      );
    }

    final recurring = [
      for (final group in groups.entries)
        if (_specific(group.key) && group.value.length > 1)
          MachineFaultRecurrence(group.key, group.value,
              frequency(group.value.length, previousCounts[group.key] ?? 0)),
    ]..sort((a, b) => b.repeatCount.compareTo(a.repeatCount));

    final confirmed = failures.toList()..sort();
    final runs = <Duration>[];
    for (var i = 1; i < confirmed.length; i++) {
      final pair = MachineTimeRange(confirmed[i - 1], confirmed[i]);
      if (!complete(pair)) continue;
      final run = operating(pair.start, pair.end);
      if (run != null) runs.add(run);
    }
    final resolutions = events.map((e) => e.resolution).whereType<Duration>()
        .toList()..sort();
    final repairs = events.map((e) => e.repair).whereType<Duration>().toList();

    List<MachineFaultPoint> series(List<MachineUsageBucket> buckets,
        {bool daily = false}) {
      final result = <MachineFaultPoint>[];
      var index = 0;
      for (final bucket in buckets) {
        final range = bucket.range;
        final first = index;
        final samples = <Duration>[];
        while (index < events.length &&
            events[index].reportedAt.isBefore(range.end)) {
          final duration = events[index++].resolution;
          if (duration != null) samples.add(duration);
        }
        final known = complete(range);
        final amount = bucket.coverage == MachineUsageCoverage.complete
            ? bucket.usage : null;
        result.add((
          range: range,
          reports: known || index > first ? index - first : null,
          complete: known,
          meanResolution: _mean(samples),
          downtime: downtime.durationIn(range),
          usage: amount,
          intense: daily && amount != null &&
              range.duration == const Duration(days: 1)
              ? amount >= usage.intensityThreshold : null,
        ));
      }
      return result;
    }

    final daily = series(usage.daily, daily: true);
    return MachineFaultAnalysis(
      monthlySessions: _monthlySessions(usage.monthly, data.sessions),
      usage: usage,
      frequency: frequency(events.length, previousCount),
      lastReportAt: reports.lastOrNull?.reportedAt.toUtc(),
      ignoredReports: ignored,
      gaps: !full && unavailableVersions.any((e) =>
          !e.reportedAt.isBefore(window.start) && !latest.containsKey(e.id))
          ? [window] : coverage.gaps(window),
      events: events,
      recurring: recurring,
      categories: {for (final group in groups.entries) group.key: group.value.length},
      downtime: downtime.summary,
      reliability: (
        meanReportInterval: full && events.length >= 2
            ? events.last.reportedAt.difference(events.first.reportedAt) ~/
                (events.length - 1) : null,
        meanResolution: _mean(resolutions),
        shortestResolution: resolutions.firstOrNull,
        longestResolution: resolutions.lastOrNull,
        mtbf: _mean(runs),
        mttr: _mean(repairs),
        operatingIntervals: List<Duration>.unmodifiable(runs),
        repairSamples: repairs.length,
      ),
      exposure: _exposure(daily),
      daily: daily,
      weekly: series(usage.weekly),
      monthly: series(usage.monthly),
    );
  }

  // A session crossing a boundary is present in both monthly denominators.
  // Use range increments so each month need not rescan the entire history.
  List<int?> _monthlySessions(
    List<MachineUsageBucket> months, List<MachineTimeRange> sessions,
  ) {
    if (months.isEmpty) return const [];
    final changes = List<int>.filled(months.length + 1, 0);
    int index(DateTime instant, {required bool end}) {
      var low = 0;
      var high = months.length;
      while (low < high) {
        final mid = (low + high) ~/ 2;
        final range = months[mid].range;
        if (end ? range.start.isBefore(instant) : !range.end.isAfter(instant)) {
          low = mid + 1;
        } else {
          high = mid;
        }
      }
      return low;
    }
    for (final session in sessions) {
      if (!session.end.isAfter(months.first.range.start)) continue;
      changes[index(session.start, end: false)]++;
      changes[index(session.end, end: true)]--;
    }
    var count = 0;
    return List<int?>.generate(months.length, (i) {
      count += changes[i];
      return months[i].coverage == MachineUsageCoverage.complete ? count : null;
    });
  }

  bool _specific(MachineFaultCategory category) =>
      category != MachineFaultCategory.unknown &&
      category != MachineFaultCategory.other;

  Duration? _mean(List<Duration> values) => values.isEmpty
      ? null : values.reduce((a, b) => a + b) ~/ values.length;

  MachineFaultExposure _exposure(List<MachineFaultPoint> daily) {
    var high = 0, normal = 0, highReports = 0, normalReports = 0;
    for (final point in daily) {
      if (!point.complete || point.intense == null) continue;
      if (point.intense!) {
        high++;
        highReports += point.reports!;
      } else {
        normal++;
        normalReports += point.reports!;
      }
    }
    final comparable = high >= 2 && normal >= 2;
    return (
      intenseDays: high,
      otherDays: normal,
      intenseDayReports: highReports,
      otherDayReports: normalReports,
      intenseRate: comparable ? highReports / high : null,
      otherRate: comparable ? normalReports / normal : null,
    );
  }
}
