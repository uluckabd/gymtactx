import '../model/machine_cost_analysis.dart';
import '../model/machine_maintenance_analysis.dart';
import '../model/machine_maintenance_record.dart';
import '../model/machine_risk_assessment.dart';
import '../model/machine_risk_config.dart';

typedef _Cycle = ({MachineMaintenanceType type, Duration interval, double mean,
    DateTime last});

class MachineCostProjector {
  const MachineCostProjector(this.config);
  final MachineRiskConfig config;

  List<CostProjection> project(
    MachineMaintenanceAnalysis plan,
    MachineRiskForecast forecast,
    MachineEconomicProfile? profile,
    String currency,
  ) {
    final now = plan.asOf;
    final pending = plan.records.where((r) =>
        r.status == MachineMaintenanceStatus.scheduled).toList();
    final cycles = <_Cycle>[];
    for (final type in MachineMaintenanceType.values) {
      // Failures are not scheduled events. Never extrapolate corrective work.
      if (type == MachineMaintenanceType.corrective) continue;
      final history = plan.completed.where((r) => r.type == type).toList();
      if (history.length < 3 || history.any((r) =>
          r.cost == null || r.currency!.trim().toUpperCase() != currency)) {
        continue;
      }
      final last = history.last.completedAt!;
      final span = last.difference(history.first.completedAt!);
      final interval = span ~/ (history.length - 1);
      if (span < const Duration(days: 30) || interval < const Duration(days: 1) ||
          now.difference(last) > interval * 2 ||
          plan.records.any((r) => r.type == type &&
              r.status == MachineMaintenanceStatus.inProgress)) {
        continue;
      }
      cycles.add((
        type: type, interval: interval, last: last,
        mean: recordedSum(history.map((r) => r.cost))! / history.length,
      ));
    }

    final result = <CostProjection>[];
    for (final scenario in RiskScenario.values) {
      final factor = switch (scenario) {
        RiskScenario.increased => config.increase,
        RiskScenario.decreased => config.decrease,
        _ => 1.0,
      };
      final delay = scenario == RiskScenario.maintenanceDelayed;
      final maintenance = delay || scenario == RiskScenario.maintenanceDone;
      if (maintenance && pending.isEmpty) continue;
      final planned = <CostEvent>[];
      final estimated = <CostEvent>[];
      final end = now.add(const Duration(days: 180));
      final anchors = <MachineMaintenanceType, DateTime>{};
      for (final item in pending) {
        final scheduled = item.scheduledAt.isBefore(now) ? now : item.scheduledAt;
        final date = delay ? scheduled.add(config.delay) : scheduled;
        // Reserve even unpriced or differently denominated appointments.
        anchors[item.type] = date;
        if (item.currency?.trim().toUpperCase() == currency && item.cost != null) {
          planned.add((date: date, type: item.type, recordId: item.id, amount: item.cost));
        }
      }
      var hasEstimate = false;
      for (final cycle in cycles) {
        final driven = profile?.usageDriven.contains(cycle.type) ?? false;
        if (driven && (forecast.assessment.awaitingRelease ||
            forecast.series[scenario]?.firstOrNull?.expectedUsage == null)) {
          continue;
        }
        final micros = cycle.interval.inMicroseconds / (driven ? factor : 1.0);
        if (!micros.isFinite || micros < Duration.microsecondsPerDay ||
            micros > 8640000000000000000 - now.microsecondsSinceEpoch) {
          continue;
        }
        final step = Duration(microseconds: micros.round());
        final anchor = anchors[cycle.type] ?? cycle.last;
        if (anchor.isAfter(end)) continue;
        hasEstimate = true;
        // A scheduled job replaces the next inferred cycle of its own type.
        var next = anchor.add(step);
        if (!next.isAfter(now)) {
          next = next.add(step * (now.difference(next).inMicroseconds ~/
              step.inMicroseconds + 1));
        }
        while (!next.isAfter(end)) {
          estimated.add((date: next, type: cycle.type, recordId: null, amount: cycle.mean));
          next = next.add(step);
        }
      }
      estimated.sort((a, b) => a.date.compareTo(b.date));
      for (final horizon in CostHorizon.values) {
        final cutoff = now.add(Duration(days: horizon.days));
        result.add(CostProjection(
          scenario: scenario, horizon: horizon, usageFactor: factor,
          planned: planned.where((e) => !e.date.isAfter(cutoff)),
          estimated: estimated.where((e) => !e.date.isAfter(cutoff)),
          hasEstimate: hasEstimate,
        ));
      }
    }
    return result;
  }
}
