import '../model/machine_usage_analysis.dart';
import 'machine_usage_intervals.dart';

/// Null offset uses device-local calendar rules, including DST.
/// A fixed offset supports gyms such as UTC+03:00 on remote devices.
class MachineUsageCalendar {
  MachineUsageCalendar(this.offset) {
    if (offset != null && offset!.abs() > const Duration(hours: 14)) {
      throw ArgumentError.value(offset, 'offset');
    }
  }

  final Duration? offset;

  DateTime _local(DateTime instant) =>
      offset == null ? instant.toLocal() : instant.toUtc().add(offset!);

  DateTime _midnight(DateTime local, int daysBack) => offset == null
      ? DateTime(local.year, local.month, local.day - daysBack).toUtc()
      : DateTime.utc(
          local.year,
          local.month,
          local.day - daysBack,
        ).subtract(offset!);

  MachineTimeRange window(
    MachineUsagePeriod period,
    DateTime asOf,
    MachineTimeRange? custom,
  ) {
    final end = asOf.toUtc();
    if (period == MachineUsagePeriod.custom) {
      if (custom == null) throw ArgumentError('Custom range required.');
      return MachineTimeRange(
        custom.start.isAfter(end) ? end : custom.start,
        custom.end.isBefore(end) ? custom.end : end,
      );
    }
    final days = switch (period) {
      MachineUsagePeriod.today => 1,
      MachineUsagePeriod.last7Days => 7,
      MachineUsagePeriod.last15Days => 15,
      MachineUsagePeriod.last30Days => 30,
      MachineUsagePeriod.last90Days => 90,
      MachineUsagePeriod.custom => throw StateError('Custom range required.'),
    };
    return MachineTimeRange(_midnight(_local(end), days - 1), end);
  }

  final hourly = List<Duration?>.filled(24, null);
  final weekdays = List<Duration?>.filled(7, null);
  final _days = <DateTime, _Bucket>{};
  final _weeks = <DateTime, _Bucket>{};
  final _months = <DateTime, _Bucket>{};

  List<MachineUsageBucket> get daily => _series(_days);
  List<MachineUsageBucket> get weekly => _series(_weeks);
  List<MachineUsageBucket> get monthly => _series(_months);

  List<MachineUsageBucket> _series(Map<DateTime, _Bucket> buckets) => [
    for (final bucket in buckets.values) bucket.build(),
  ];

  void aggregate(
    MachineTimeRange window,
    MachineUsageIntervals usage,
    MachineUsageIntervals coverage,
  ) {
    final used = _Cursor(usage.ranges);
    final monitored = _Cursor(coverage.ranges);
    var start = window.start;
    while (start.isBefore(window.end)) {
      final local = _local(start);
      final day = DateTime.utc(local.year, local.month, local.day);
      final week = day.subtract(Duration(days: local.weekday - 1));
      final month = DateTime.utc(local.year, local.month);
      final elapsed = Duration(
        minutes: local.minute,
        seconds: local.second,
        milliseconds: local.millisecond,
        microseconds: local.microsecond,
      );
      var end = start.add(const Duration(hours: 1) - elapsed);
      if (end.isAfter(window.end)) end = window.end;
      final slice = MachineTimeRange(start, end);
      final amount = used.take(slice);
      final covered = monitored.take(slice);
      if (amount > Duration.zero || covered > Duration.zero) {
        final h = local.hour;
        final d = local.weekday - 1;
        hourly[h] = (hourly[h] ?? Duration.zero) + amount;
        weekdays[d] = (weekdays[d] ?? Duration.zero) + amount;
      }
      (_days[day] ??= _Bucket(start)).add(end, amount, covered);
      (_weeks[week] ??= _Bucket(start)).add(end, amount, covered);
      (_months[month] ??= _Bucket(start)).add(end, amount, covered);
      start = end;
    }
  }
}

class _Bucket {
  _Bucket(this.start);
  final DateTime start;
  late DateTime end;
  Duration? amount;
  Duration covered = Duration.zero;

  void add(DateTime until, Duration usage, Duration observed) {
    end = until;
    covered += observed;
    if (usage > Duration.zero || observed > Duration.zero) {
      amount = (amount ?? Duration.zero) + usage;
    }
  }

  MachineUsageBucket build() =>
      MachineUsageBucket(MachineTimeRange(start, end), amount, covered);
}

class _Cursor {
  _Cursor(this.ranges);
  final List<MachineTimeRange> ranges;
  int index = 0;

  Duration take(MachineTimeRange slice) {
    var sum = Duration.zero;
    while (index < ranges.length && ranges[index].start.isBefore(slice.end)) {
      final range = ranges[index];
      sum += range.intersect(slice)?.duration ?? Duration.zero;
      if (range.end.isAfter(slice.end)) break;
      index++;
    }
    return sum;
  }
}
