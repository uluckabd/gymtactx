import 'dart:math' as math;

import '../model/machine_maintenance_policy.dart';
import '../model/machine_risk_assessment.dart';
import 'machine_risk_inputs.dart';
import 'machine_risk_scorer.dart';

class MachineRiskProjection {
  const MachineRiskProjection(this.scorer);
  final MachineRiskScorer scorer;

  List<MachineRiskPoint> project(
    MachineRiskInputs input,
    MachineRiskAssessment current,
    RiskScenario scenario,
    RiskPeriod period,
    DateTime? authorizedReleaseAt, {
    DateTime? assumedService,
    double? usageMultiplier,
    Duration? assumedDelay,
  }) {
    final config = scorer.config;
    final plan = input.plan;
    final start = plan.asOf;
    final scheduled = assumedService ?? plan.nextPlannedAt;
    final serviceScenario = scenario == RiskScenario.maintenanceDone ||
        scenario == RiskScenario.maintenanceDelayed;
    final applicable = !serviceScenario || scheduled != null;
    final service = scheduled == null ? null :
        scheduled.isBefore(start) ? start : scheduled.toUtc();
    final delayed = scenario == RiskScenario.maintenanceDelayed
        ? service?.add(assumedDelay ?? config.delay) : null;
    final factor = usageMultiplier ?? switch (scenario) {
      RiskScenario.increased => config.increase,
      RiskScenario.decreased => config.decrease,
      _ => 1.0,
    };
    final original = input.values;
    final month = original[RiskFactor.usage30];
    final week = original[RiskFactor.usage7];
    // Blend recent and monthly rates; bound the trend adjustment to ±25%.
    final trend = week == null || month == null || month <= 0 ? 0.0 :
        ((week / month - 1) / 2).clamp(-0.25, 0.25).toDouble();
    final rate = month == null ? null :
        (month * (1 + trend) * factor).clamp(0.0, 24.0).toDouble();
    final sessions = input.evidence.sessions / 30 * (1 + trend) * factor;
    final timeLimit = plan.policies[MaintenanceCriterion.usageTime]?.usageLimit;
    final countLimit = plan.policies[MaintenanceCriterion.usageCount]?.sessionLimit;
    final calendar = plan.dueDates[MaintenanceCriterion.calendar];
    // Delaying the appointment does not extend the original service limit.
    final deadlines = <DateTime>[
      if (scheduled != null) scheduled,
      if (calendar != null) calendar,
      if (scheduled == null && plan.completed.lastOrNull?.nextMaintenanceAt != null)
        plan.completed.last.nextMaintenanceAt!,
    ]..sort();

    final points = <MachineRiskPoint>[];
    final rolling = <int, RiskFactor>{
      7: RiskFactor.usage7, 30: RiskFactor.usage30, 90: RiskFactor.usage90,
    };
    final totals = <int, double>{
      for (final e in rolling.entries)
        if (original[e.value] != null) e.key: original[e.value]! * e.key,
    };
    final projected = <double>[];
    var hours = 0.0;
    var sessionCount = 0.0;
    var serviceHours = 0.0;
    var serviceCount = 0.0;
    for (var i = 0; i < period.days; i++) {
      final from = start.add(Duration(days: i));
      final date = from.add(const Duration(days: 1));
      bool inDay(DateTime at) => at.isAfter(from) && !at.isAfter(date);
      final release = input.blocked ? authorizedReleaseAt : null;
      final waiting = input.blocked && (release == null || !release.isBefore(date));
      final activeStart = release != null && release.isAfter(from) ? release : from;
      final fraction = waiting ? 0.0 : date.difference(activeStart).inMicroseconds /
          Duration.microsecondsPerDay;
      final extra = (rate ?? 0) * fraction;
      hours += extra;
      sessionCount += sessions * fraction;
      projected.add(extra);
      final values = {...original};
      for (final entry in rolling.entries) {
        final n = entry.key;
        if (!totals.containsKey(n)) continue;
        final removed = i < n ? input.trailingHours[n - i - 1] : projected[i - n];
        totals[n] = math.max(0.0, totals[n]! + extra - removed);
        values[entry.value] = totals[n]! / n;
      }
      if (original[RiskFactor.cumulativeHours] case final base?) {
        values[RiskFactor.cumulativeHours] = base + hours;
      }
      final completion = scenario == RiskScenario.maintenanceDone ? service : delayed;
      final done = completion != null && !completion.isAfter(date);
      final justDone = done && (inDay(completion) || (i == 0 && completion == start));
      if (justDone) {
        final after = date.difference(completion.isAfter(activeStart) ? completion : activeStart)
            .inMicroseconds.clamp(0, Duration.microsecondsPerDay) /
            Duration.microsecondsPerDay;
        serviceHours = hours - (rate ?? 0) * after;
        serviceCount = sessionCount - sessions * after;
      }

      // Only the service clock and counters reset in the completion scenario.
      // Faults, downtime, irregularity and part histories remain unchanged.
      final afterHours = done ? hours - serviceHours : hours;
      final afterCount = done ? sessionCount - serviceCount : sessionCount;
      final age = original[RiskFactor.serviceAge];
      if (done) {
        values[RiskFactor.serviceAge] =
            date.difference(completion).inMicroseconds / Duration.microsecondsPerDay;
        values[RiskFactor.hoursSinceService] = afterHours;
        values[RiskFactor.overdueDays] = 0;
      } else {
        if (age != null) values[RiskFactor.serviceAge] = age + i + 1;
        if (original[RiskFactor.hoursSinceService] case final base?) {
          values[RiskFactor.hoursSinceService] = base + hours;
        }
        if (deadlines.isNotEmpty) {
          values[RiskFactor.overdueDays] = math.max(0.0,
              date.difference(deadlines.first).inMicroseconds / Duration.microsecondsPerDay);
        }
      }
      final limits = <double>[
        if (timeLimit != null && (done || plan.progress.timeRatio != null))
          (done ? 0.0 : plan.progress.timeRatio!) +
              afterHours * 3600000000 / timeLimit.inMicroseconds,
        if (countLimit != null && (done || plan.progress.countRatio != null))
          (done ? 0.0 : plan.progress.countRatio!) + afterCount / countLimit,
      ];
      if (limits.isNotEmpty) values[RiskFactor.limitRatio] = limits.reduce(math.max);
      final valid = applicable && !waiting && current.score.value != null && rate != null;
      points.add(MachineRiskPoint(
        date: date, kind: RiskPointKind.projected, scenario: scenario,
        requiresRelease: input.blocked,
        expectedUsage: valid ? Duration(microseconds: (extra * 3600000000).round()) : null,
        score: valid ? scorer.evaluate(values, input.gaps,
            blocked: input.blocked, openFault: input.openFault) : null,
        events: [
          ...input.events.where((event) => inDay(event.date) &&
              (assumedService == null || event.kind != RiskEventKind.maintenancePlanned)),
          if (justDone)
            (date: completion, kind: RiskEventKind.assumedCompletion, id: null),
          if (delayed != null && service != null &&
              (inDay(service) || (i == 0 && service == start)))
            (date: service, kind: RiskEventKind.assumedDelay, id: null),
          if (release != null && inDay(release))
            (date: release, kind: RiskEventKind.conditionalRelease, id: null),
        ],
      ));
    }
    return List.unmodifiable(points);
  }
}
