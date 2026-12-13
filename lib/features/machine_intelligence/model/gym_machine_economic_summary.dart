import 'gym_machine_risk_summary.dart';
import 'machine_cost_analysis.dart';
import 'machine_economic_analysis.dart';
import 'machine_risk_assessment.dart';
import 'machine_usage_analysis.dart';

enum MachineComparison {
  usageHours, costPerHour, faultsPer30Days, availability, recordedCost, downtimeHours,
}

typedef MachineComparisonPoint = ({
  String machineId,
  String? machineType,
  double value,
  String? currency,
});

class GymMachineEconomicSummary {
  GymMachineEconomicSummary({
    required this.gymId,
    required this.isDemo,
    required this.period,
    required Iterable<MachineEconomicAnalysis> analyses,
  }) : machines = List.unmodifiable(analyses) {
    final seen = <String>{};
    for (final item in machines) {
      final range = item.usage.current.range;
      if (item.gymId != gymId || item.isDemo != isDemo ||
          range.start != period.start || range.end != period.end ||
          !seen.add(item.machineId)) {
        throw ArgumentError('Mixed economic scope or duplicate machine.');
      }
    }
  }

  final String gymId;
  final bool isDemo;
  final MachineTimeRange period;
  final List<MachineEconomicAnalysis> machines;
  late final GymMachineRiskSummary risk = GymMachineRiskSummary(
    gymId: gymId, isDemo: isDemo, asOf: period.end,
    assessments: machines.map((m) => m.risk),
  );
  late final List<MachineEconomicAnalysis> review = List.unmodifiable(
    machines.where((m) => m.reviewRecommended),
  );
  late final List<MachineEconomicAnalysis> missingCosts = List.unmodifiable(
    machines.where((m) => m.costs.missingCosts),
  );

  late final Map<String, double> totals = _sum((c) => c.total);
  late final Map<String, double> periodTotals = _sum((c) => c.periodTotal);
  late final Map<String, double> planned30Days = _sum((c) => c.scenarios
      .where((p) => p.scenario == RiskScenario.current && p.horizon == CostHorizon.days30)
      .firstOrNull?.knownPlanned);

  Map<String, double> _sum(double? Function(CurrencyMaintenanceCosts) select) {
    final sums = <String, double>{};
    for (final machine in machines) {
      for (final item in machine.costs.currencies.values) {
        final value = select(item);
        if (value != null) sums[item.currency] = recordedSum([sums[item.currency], value])!;
      }
    }
    return Map.unmodifiable(sums);
  }

  /// Only observed machine-time enters the denominator.
  late final Duration covered = machines.fold(Duration.zero,
      (total, m) => total + m.faults.downtime.covered);
  late final Duration observedDown = machines.fold(Duration.zero,
      (total, m) => total + (m.faults.downtime.total ?? Duration.zero));
  double? get availability => covered == Duration.zero ? null :
      1 - observedDown.inMicroseconds / covered.inMicroseconds;

  late final List<MachineEconomicAnalysis> capacitySample = List.unmodifiable(
    machines.where((m) => m.utilization != null),
  );
  late final double? utilization = economicRatio(
    capacitySample.fold<double>(0, (n, m) => n + m.usage.usageWithinCapacity!.inMicroseconds),
    capacitySample.fold<int>(0, (n, m) => n + m.availableWorkingTime!.inMicroseconds),
  );

  /// Raw totals are descriptive. Peer comparisons require a matching type.
  List<MachineComparisonPoint> rank(
    MachineComparison metric, {
    String? currency,
    String? machineType,
  }) {
    final monetary = metric == MachineComparison.costPerHour ||
        metric == MachineComparison.recordedCost;
    final code = currency?.trim().toUpperCase();
    if (monetary && (code == null || code.isEmpty)) {
      throw ArgumentError('Currency required for cost comparisons.');
    }
    final result = <MachineComparisonPoint>[];
    for (final machine in machines) {
      final type = machine.profile?.machineType;
      if (machineType != null && type != machineType) continue;
      final usage = machine.usage;
      final costs = machine.costs;
      final priced = costs.currencies[code];
      final faults = machine.faults;
      final value = switch (metric) {
        MachineComparison.usageHours =>
          usage.current.coverage == MachineUsageCoverage.complete
              ? usage.totalUsage!.inMicroseconds / 3600000000 : null,
        MachineComparison.costPerHour => priced?.perHour,
        MachineComparison.faultsPer30Days => faults.gaps.isEmpty
            ? economicRatio(faults.total?.toDouble(),
                period.duration.inMicroseconds / const Duration(days: 30).inMicroseconds)
            : null,
        MachineComparison.availability => machine.availability,
        MachineComparison.recordedCost =>
          costs.unpricedInPeriod == 0 ? priced?.periodTotal : null,
        MachineComparison.downtimeHours => machine.availability == null
            ? null : faults.downtime.total!.inMicroseconds / 3600000000,
      };
      if (value == null || !value.isFinite) continue;
      result.add((
        machineId: machine.machineId, machineType: type,
        value: value,
        currency: monetary ? code : null,
      ));
    }
    result.sort((a, b) {
      final order = b.value.compareTo(a.value);
      return order == 0 ? a.machineId.compareTo(b.machineId) : order;
    });
    return List.unmodifiable(result);
  }

  Map<String, List<MachineComparisonPoint>> peers(
    MachineComparison metric, {String? currency}
  ) {
    final groups = <String, List<MachineComparisonPoint>>{};
    for (final point in rank(metric, currency: currency)) {
      final type = point.machineType;
      if (type != null) (groups[type] ??= []).add(point);
    }
    return Map.unmodifiable({
      for (final group in groups.entries)
        if (group.value.length >= 2)
          group.key: List<MachineComparisonPoint>.unmodifiable(group.value),
    });
  }
}
