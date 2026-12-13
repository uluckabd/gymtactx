import '../../gym_inventory/widget/gym_machine_status.dart';
import '../model/machine_fault_analysis.dart';
import '../model/machine_history_snapshot.dart';
import '../model/machine_usage_analysis.dart';
import 'machine_usage_intervals.dart';

class MachineDowntimeAnalyzer {
  MachineDowntimeAnalyzer(MachineHistorySnapshot history, this.window) {
    final baseline = history.statusBaseline;
    final seen = <String>{};
    final events = history.statusRecords.where((event) =>
        event.changedAt.isBefore(window.end) &&
        (baseline == null || !event.changedAt.isBefore(baseline.at)) &&
        seen.add(event.id)).toList()
      ..sort((a, b) => a.changedAt.compareTo(b.changedAt));

    var cursor = baseline?.at;
    var status = baseline?.status;
    DateTime? outageStart;
    final known = <MachineTimeRange>[];
    final faulty = <MachineTimeRange>[];
    final maintenance = <MachineTimeRange>[];
    final completed = <Duration>[];

    void append(DateTime end) {
      final start = cursor;
      if (start == null || !start.isBefore(end)) return;
      final part = MachineTimeRange(start, end).intersect(window);
      if (part == null) return;
      known.add(part);
      if (status == GymMachineStatus.faulty) faulty.add(part);
      if (status == GymMachineStatus.underMaintenance) maintenance.add(part);
    }

    for (final event in events) {
      if (status == event.previousStatus) {
        append(event.changedAt);
      } else {
        // A missing transition makes the preceding interval unreliable.
        outageStart = null;
      }
      if (event.previousStatus == GymMachineStatus.active) {
        outageStart = event.changedAt;
      } else if (event.isReturnToService) {
        if (outageStart != null && !outageStart.isBefore(window.start) &&
            event.changedAt.isAfter(outageStart)) {
          completed.add(event.changedAt.difference(outageStart));
        }
        outageStart = null;
      }
      cursor = event.changedAt;
      status = event.newStatus;
    }
    append(window.end);
    _known = MachineUsageIntervals(known);
    _down = MachineUsageIntervals([...faulty, ...maintenance]);
    final covered = _known.sum(window);
    final total = _down.sum(window);
    final full = covered > Duration.zero && covered == window.duration;
    final observed = covered > Duration.zero;
    summary = (
      covered: covered,
      total: observed ? total : null,
      faulty: observed ? MachineUsageIntervals(faulty).sum(window) : null,
      maintenance: observed ? MachineUsageIntervals(maintenance).sum(window) : null,
      ongoing: !observed ? null : status == GymMachineStatus.active
          ? Duration.zero
          : outageStart == null ? null : window.end.difference(outageStart),
      meanCompleted: completed.isEmpty ? null :
          completed.reduce((a, b) => a + b) ~/ completed.length,
      availability: full ? 1 - total.inMicroseconds / covered.inMicroseconds : null,
      episodes: _down.ranges,
    );
  }

  final MachineTimeRange window;
  late final MachineUsageIntervals _known;
  late final MachineUsageIntervals _down;
  late final MachineDowntime summary;

  Duration? durationIn(MachineTimeRange period) =>
      _known.sum(period) == period.duration ? _down.sum(period) : null;
}
