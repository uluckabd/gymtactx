import '../../gym_inventory/widget/gym_machine_status.dart';
import '../model/machine_history_snapshot.dart';
import '../model/machine_usage_analysis.dart';

/// Sorted, disjoint half-open intervals for one physical machine.
class MachineUsageIntervals {
  MachineUsageIntervals._(this.ranges, this.overlaps);

  factory MachineUsageIntervals(Iterable<MachineTimeRange> input) {
    final sorted =
        input.where((range) => range.duration > Duration.zero).toList()
          ..sort((a, b) => a.start.compareTo(b.start));
    final result = <MachineTimeRange>[];
    var overlaps = 0;
    for (final range in sorted) {
      if (result.isEmpty || range.start.isAfter(result.last.end)) {
        result.add(range);
        continue;
      }
      final last = result.last;
      if (range.start.isBefore(last.end)) overlaps++;
      if (range.end.isAfter(last.end)) {
        result.last = MachineTimeRange(last.start, range.end);
      }
    }
    return MachineUsageIntervals._(List.unmodifiable(result), overlaps);
  }

  final List<MachineTimeRange> ranges;
  final int overlaps;

  List<MachineTimeRange> gaps(MachineTimeRange window) {
    var cursor = window.start;
    final missing = <MachineTimeRange>[];
    for (final range in within(window)) {
      if (cursor.isBefore(range.start)) {
        missing.add(MachineTimeRange(cursor, range.start));
      }
      cursor = range.end;
    }
    if (cursor.isBefore(window.end)) {
      missing.add(MachineTimeRange(cursor, window.end));
    }
    return missing;
  }

  Iterable<MachineTimeRange> within(MachineTimeRange window) sync* {
    var low = 0;
    var high = ranges.length;
    while (low < high) {
      final mid = (low + high) ~/ 2;
      if (ranges[mid].end.isAfter(window.start)) {
        high = mid;
      } else {
        low = mid + 1;
      }
    }
    for (var i = low; i < ranges.length; i++) {
      final range = ranges[i];
      if (!range.start.isBefore(window.end)) break;
      final clipped = range.intersect(window);
      if (clipped != null) yield clipped;
    }
  }

  Duration sum(MachineTimeRange window) => within(
    window,
  ).fold(Duration.zero, (total, range) => total + range.duration);

  Duration intersectionDuration(Iterable<MachineTimeRange> sortedRanges) {
    var i = 0;
    var total = Duration.zero;
    for (final other in sortedRanges) {
      while (i < ranges.length && ranges[i].start.isBefore(other.end)) {
        total += ranges[i].intersect(other)?.duration ?? Duration.zero;
        if (ranges[i].end.isAfter(other.end)) break;
        i++;
      }
    }
    return total;
  }

  static MachineUsageIntervals? capacity(
    MachineHistorySnapshot history,
    MachineCapacitySchedule schedule,
    MachineTimeRange window,
  ) {
    if (schedule.gymId != history.gymId ||
        schedule.machineId != history.machineId ||
        schedule.isDemo != history.isDemo) {
      throw ArgumentError('Capacity schedule scope mismatch.');
    }
    if (schedule.period.start.isAfter(window.start) ||
        schedule.period.end.isBefore(window.end)) {
      return null;
    }
    final events =
        history.statusRecords
            .where(
              (event) =>
                  !event.changedAt.isBefore(schedule.period.start) &&
                  event.changedAt.isBefore(window.end),
            )
            .toList()
          ..sort((a, b) => a.changedAt.compareTo(b.changedAt));

    var status = schedule.initialStatus;
    var cursor = schedule.period.start;
    final active = <MachineTimeRange>[];
    void advance(DateTime until) {
      if (status == GymMachineStatus.active && cursor.isBefore(until)) {
        active.add(MachineTimeRange(cursor, until));
      }
      cursor = until;
    }

    for (final event in events) {
      if (event.previousStatus != status) return null;
      advance(event.changedAt);
      status = event.newStatus;
    }
    advance(window.end);

    final available = <MachineTimeRange>[];
    var i = 0;
    for (final open in MachineUsageIntervals(
      schedule.openings,
    ).within(window)) {
      while (i < active.length && active[i].start.isBefore(open.end)) {
        final range = active[i].intersect(open);
        if (range != null) available.add(range);
        if (active[i].end.isAfter(open.end)) break;
        i++;
      }
    }
    return MachineUsageIntervals._(available, 0);
  }
}
