import 'dart:math' as math;

import '../model/machine_history_snapshot.dart';
import '../model/machine_maintenance_analysis.dart';
import '../model/machine_maintenance_record.dart';
import '../model/machine_risk_assessment.dart';
import '../model/machine_risk_config.dart';
import '../model/machine_usage_analysis.dart';
import 'machine_fault_analyzer.dart';
import 'machine_usage_analyzer.dart';
import 'machine_usage_intervals.dart';

double? _hours(Duration? duration) =>
    duration == null ? null : duration.inMicroseconds / 3600000000;

class MachineRiskInputs {
  MachineRiskInputs(
    this.plan,
    MachineHistorySnapshot history,
    MachineUsageAnalyzer analyzer,
    MachineRiskConfig config,
  ) {
    final now = plan.asOf;
    final faults = plan.faults;
    final usageCoverage = MachineUsageIntervals(history.usageCoverage);
    final faultCoverage = MachineUsageIntervals(history.faultCoverage);
    final latest = usageCoverage.ranges.lastWhereOrNullBefore(now);
    final end = latest == null || latest.end.isAfter(now) ? now : latest.end;
    final age = latest == null ? null : now.difference(end);
    MachineTimeRange window(int days) =>
        MachineTimeRange(end.subtract(Duration(days: days)), end);
    final sample = analyzer.analyzeWithIntervals(
      history, period: MachineUsagePeriod.custom, custom: window(30), asOf: end,
    );
    final month = sample.analysis;
    trailingHours = List.unmodifiable([
      for (var day = 0; day < 90; day++)
        _hours(sample.usage.sum(MachineTimeRange(
          end.subtract(Duration(days: day + 1)),
          end.subtract(Duration(days: day)),
        )))!,
    ]);
    final count = month.sessionCount ?? 0;
    final coverage = sample.coverage.sum(window(90));
    final reportsCovered = faultCoverage.sum(window(90));
    // The planner can span years. Use equal, covered 30-day periods when
    // the entire service history has no comparable preceding period.
    final recentFaults = faults.frequency.change == null &&
        faultCoverage.sum(window(30)) == const Duration(days: 30)
        ? MachineFaultAnalyzer(usageAnalyzer: analyzer).analyze(
            history, period: MachineUsagePeriod.custom, asOf: end,
            custom: window(30),
          )
        : faults;
    final availability = faults.downtime.availability;
    final inconsistencies = month.ignoredRecords + month.overlappingRecords +
        faults.ignoredReports + faults.unknownStatuses +
        history.maintenanceRecords.where((r) =>
            !(r.recordedAt?.isAfter(now) ?? false) &&
            !(r.completedAt?.isAfter(now) ?? false) &&
            !(r.startedAt?.isAfter(now) ?? false)).length - plan.records.length;
    evidence = (
      usageCoverage: coverage, faultCoverage: reportsCovered,
      statusCoverage: faults.downtime.covered, dataAge: age, sessions: count,
      completedServices: plan.completed.length,
      inconsistencies: inconsistencies,
    );
    gaps = Set.unmodifiable({
      if (month.current.coverage != MachineUsageCoverage.complete)
        RiskGap.shortHistory,
      if (count < config.minSessions) RiskGap.fewSessions,
      if (coverage < const Duration(days: 90) || age != Duration.zero)
        RiskGap.missingUsage,
      if (faults.gaps.isNotEmpty) RiskGap.missingFaults,
      if (plan.completed.isEmpty || !plan.sufficientData) RiskGap.missingMaintenance,
      if (availability == null) RiskGap.missingStatus,
      if (age == null || age > config.maxAge) RiskGap.stale,
      if (inconsistencies > 0) RiskGap.inconsistent,
    });

    double? daily(int days) {
      final period = window(days);
      if (sample.coverage.sum(period) != period.duration) return null;
      return _hours(sample.usage.sum(period))! / days;
    }

    final reliable = faults.reliability;
    final intervals = reliable.operatingIntervals;
    final duration = recentFaults.usage.current.range.duration;
    final total = recentFaults.total;
    final mean = plan.meanInterval;
    final deviation = plan.intervalDeviation;
    final partCounts = plan.partCounts.values;
    final peakRepeat = faults.recurring.isEmpty ? 0 :
        faults.recurring.map((r) => r.repeatCount).reduce(math.max);
    final after = plan.recurringAfterMaintenance.length;
    final scheduled = plan.nextPlannedAt != null || plan.recommendedAt != null;
    final growth = month.comparison.percentChange;
    final progress = plan.progress;
    final ratios = [progress.timeRatio, progress.countRatio].whereType<double>();
    final used = plan.usageAfterMaintenance;
    final since = used?.current.coverage == MachineUsageCoverage.complete
        ? used?.totalUsage : null;

    values = Map.unmodifiable(<RiskFactor, double?>{
      RiskFactor.usage7: daily(7),
      RiskFactor.usage30: daily(30),
      RiskFactor.usage90: daily(90),
      RiskFactor.usageGrowth: growth == null ? null : growth / 100,
      RiskFactor.cumulativeHours: _hours(month.cumulativeUsage),
      RiskFactor.longSessionRate: count == 0 ? null : month.longSessions.length / count,
      RiskFactor.hoursSinceService: _hours(since),
      RiskFactor.reportsPerMonth: recentFaults.gaps.isEmpty && total != null
          ? total * 720 / _hours(duration)! : null,
      RiskFactor.repeatedCategory: peakRepeat > 0 || faults.gaps.isEmpty
          ? peakRepeat.toDouble() : null,
      RiskFactor.operatingInterval: _hours(intervals.lastOrNull),
      RiskFactor.repeatsAfterService: after > 0 ||
          (plan.completed.isNotEmpty && faults.gaps.isEmpty) ? after.toDouble() : null,
      RiskFactor.reportGrowth: recentFaults.frequency.percentChange == null
          ? null : recentFaults.frequency.percentChange! / 100,
      RiskFactor.overdueDays: scheduled ? _hours(plan.overdueBy ?? Duration.zero)! / 24 : null,
      RiskFactor.limitRatio: ratios.isEmpty ? null : ratios.reduce(math.max),
      RiskFactor.serviceAge: plan.sinceMaintenance == null
          ? null : _hours(plan.sinceMaintenance)! / 24,
      RiskFactor.irregularity: deviation == null || mean == null || mean == Duration.zero
          ? null : deviation.inMicroseconds / mean.inMicroseconds,
      RiskFactor.repeatedParts: partCounts.isEmpty ? null :
          (partCounts.reduce(math.max) - 1).toDouble(),
      RiskFactor.downtimeRatio: availability == null ? null : 1 - availability,
      RiskFactor.availability: availability,
      RiskFactor.resolutionHours: _hours(reliable.meanResolution),
      RiskFactor.mtbfHours: _hours(reliable.mtbf),
      RiskFactor.mttrHours: _hours(reliable.mttr),
    });

    events = List.unmodifiable(<RiskEvent>[
      for (final event in faults.events)
        (date: event.reportedAt, kind: RiskEventKind.faultReport, id: event.id),
      for (final record in plan.records)
        if (record.isCompleted)
          (date: record.completedAt!, kind: RiskEventKind.maintenanceCompleted, id: record.id)
        else if (record.status == MachineMaintenanceStatus.scheduled)
          (date: record.scheduledAt, kind: RiskEventKind.maintenancePlanned, id: record.id),
    ]..sort((a, b) => a.date.compareTo(b.date)));
  }

  final MachineMaintenanceAnalysis plan;
  late final RiskEvidence evidence;
  late final Set<RiskGap> gaps;
  late final Map<RiskFactor, double?> values;
  late final List<RiskEvent> events;
  late final List<double> trailingHours;

  bool get blocked => plan.priority == MaintenancePriority.awaitingIntervention;
  bool get openFault => plan.reasons.contains(MaintenanceReason.openFault);
}

extension on List<MachineTimeRange> {
  MachineTimeRange? lastWhereOrNullBefore(DateTime now) {
    for (final range in reversed) {
      if (range.start.isBefore(now)) return range;
    }
    return null;
  }
}
