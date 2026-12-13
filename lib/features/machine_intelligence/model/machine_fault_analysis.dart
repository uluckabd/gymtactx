import '../../machine_faults/model/machine_fault_status.dart';
import 'machine_fault_history_entry.dart';
import 'machine_usage_analysis.dart';

enum MachineFaultTrend { increasing, decreasing, stable, insufficientData }

typedef FaultFrequency = ({
  int? current,
  int? previous,
  int? change,
  double? percentChange,
  MachineFaultTrend trend,
});

typedef MachineFaultEvent = ({
  String id,
  DateTime reportedAt,
  MachineFaultStatus? status,
  MachineFaultCategory category,
  bool inferred,
  Duration? resolution,
  Duration? repair,
  Duration? usage7Days,
  Duration? usage30Days,
  DateTime? lastMaintenance,
  Duration? usageAfterMaintenance,
  bool repeatedAfterMaintenance,
});

class MachineFaultRecurrence {
  MachineFaultRecurrence(this.category, List<MachineFaultEvent> reports,
      this.frequency)
      : events = List.unmodifiable(reports),
        intervals = List.unmodifiable([
          for (var i = 1; i < reports.length; i++)
            reports[i].reportedAt.difference(reports[i - 1].reportedAt),
        ]);

  final MachineFaultCategory category;
  final FaultFrequency frequency;
  final List<MachineFaultEvent> events;
  final List<Duration> intervals;
  int get repeatCount => events.length - 1;
  DateTime get firstSeen => events.first.reportedAt;
  DateTime get lastSeen => events.last.reportedAt;
  int get afterMaintenance =>
      events.where((event) => event.repeatedAfterMaintenance).length;
}

typedef MachineFaultPoint = ({
  MachineTimeRange range,
  int? reports,
  bool complete,
  Duration? meanResolution,
  Duration? downtime,
  Duration? usage,
  bool? intense,
});

typedef MachineDowntime = ({
  Duration? total,
  Duration? faulty,
  Duration? maintenance,
  Duration? ongoing,
  Duration? meanCompleted,
  Duration covered,
  double? availability,
  List<MachineTimeRange> episodes,
});

typedef MachineFaultReliability = ({
  Duration? meanReportInterval,
  Duration? meanResolution,
  Duration? shortestResolution,
  Duration? longestResolution,
  Duration? mtbf,
  Duration? mttr,
  List<Duration> operatingIntervals,
  int repairSamples,
});

typedef MachineFaultExposure = ({
  int intenseDays,
  int otherDays,
  int intenseDayReports,
  int otherDayReports,
  double? intenseRate,
  double? otherRate,
});

class MachineFaultAnalysis {
  MachineFaultAnalysis({
    List<int?> monthlySessions = const [],
    required this.usage,
    required this.frequency,
    required this.reliability,
    required this.exposure,
    required this.downtime,
    required this.ignoredReports,
    required this.lastReportAt,
    required List<MachineTimeRange> gaps,
    required List<MachineFaultEvent> events,
    required List<MachineFaultRecurrence> recurring,
    required Map<MachineFaultCategory, int> categories,
    required List<MachineFaultPoint> daily,
    required List<MachineFaultPoint> weekly,
    required List<MachineFaultPoint> monthly,
  }) : monthlySessions = List.unmodifiable(monthlySessions),
       gaps = List.unmodifiable(gaps),
       events = List.unmodifiable(events),
       recurring = List.unmodifiable(recurring),
       categories = Map.unmodifiable(categories),
       daily = List.unmodifiable(daily),
       weekly = List.unmodifiable(weekly),
       monthly = List.unmodifiable(monthly);

  final MachineUsageAnalysis usage;
  final List<int?> monthlySessions;
  final FaultFrequency frequency;
  final MachineFaultReliability reliability;
  final MachineFaultExposure exposure;
  final MachineDowntime downtime;
  final int ignoredReports;
  final DateTime? lastReportAt;
  final List<MachineTimeRange> gaps;
  final List<MachineFaultEvent> events;
  final List<MachineFaultRecurrence> recurring;
  final Map<MachineFaultCategory, int> categories;
  final List<MachineFaultPoint> daily;
  final List<MachineFaultPoint> weekly;
  final List<MachineFaultPoint> monthly;

  Duration? get sinceLastReport => lastReportAt == null
      ? null
      : usage.current.range.end.difference(lastReportAt!);
  int? get total => frequency.current;
  late final int unknownStatuses = events.where((e) => e.status == null).length;
  late final int? resolved = _count(MachineFaultStatus.resolved);
  late final int? inMaintenance = _count(MachineFaultStatus.underMaintenance);
  int? get open => resolved == null ? null : events.length - resolved!;
  int? _count(MachineFaultStatus status) => total == null || unknownStatuses > 0
      ? null : events.where((event) => event.status == status).length;
}
