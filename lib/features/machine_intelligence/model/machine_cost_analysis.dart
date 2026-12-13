import 'machine_maintenance_record.dart';
import 'machine_risk_assessment.dart';
import 'machine_usage_analysis.dart';

enum CostHorizon {
  days30(30), days90(90), days180(180);
  const CostHorizon(this.days);
  final int days;
}

enum CostTrend { insufficient, falling, stable, rising }

/// Optional local benchmarks and acquisition data, never inferred from a name.
class MachineEconomicProfile {
  MachineEconomicProfile({
    required this.gymId,
    required this.machineId,
    required this.isDemo,
    required this.machineType,
    this.currency,
    this.highCostPerService,
    this.purchaseCost,
    this.replacementCost,
    this.commissionedAt,
    this.expectedLife,
    this.lowHoursPerDay,
    this.highHoursPerDay,
    this.longOutage,
    this.frequentOutages,
    Set<MachineMaintenanceType> usageDriven = const {},
  }) : usageDriven = Set.unmodifiable(usageDriven) {
    final prices = [purchaseCost, replacementCost, highCostPerService].whereType<double>();
    if (machineType.trim().isEmpty || machineId.trim().isEmpty || gymId.trim().isEmpty ||
        prices.any((p) => !p.isFinite || p < 0) ||
        (prices.isNotEmpty && (currency == null || currency!.trim().isEmpty)) ||
        (highCostPerService == 0) ||
        (expectedLife != null && expectedLife! <= Duration.zero) ||
        (longOutage != null && longOutage! <= Duration.zero) ||
        (frequentOutages != null && frequentOutages! < 2) ||
        [lowHoursPerDay, highHoursPerDay].whereType<double>().any(
          (h) => !h.isFinite || h < 0 || h > 24,
        ) ||
        (highHoursPerDay != null && lowHoursPerDay != null &&
            highHoursPerDay! <= lowHoursPerDay!)) {
      throw ArgumentError('Invalid economic profile.');
    }
  }

  final String gymId, machineId, machineType;
  final bool isDemo;
  final String? currency;
  final double? highCostPerService, purchaseCost, replacementCost;
  final DateTime? commissionedAt;
  final Duration? expectedLife, longOutage;
  final int? frequentOutages;
  final double? lowHoursPerDay, highHoursPerDay;
  final Set<MachineMaintenanceType> usageDriven;
  String? get currencyCode => currency?.trim().toUpperCase();
}

typedef CostPoint = ({
  MachineTimeRange period,
  double? recorded,
  int missing,
  Duration? usage,
  double? perSession,
  double? availability,
  Duration? downtime,
});

typedef CostEvent = ({
  DateTime date,
  MachineMaintenanceType type,
  String? recordId,
  double? amount,
});

class CostProjection {
  CostProjection({
    required this.scenario,
    required this.horizon,
    required this.usageFactor,
    required Iterable<CostEvent> planned,
    required Iterable<CostEvent> estimated,
    required this.hasEstimate,
  }) : planned = List.unmodifiable(planned),
       estimated = List.unmodifiable(estimated);

  final RiskScenario scenario;
  final CostHorizon horizon;
  final double usageFactor;
  final List<CostEvent> planned, estimated;
  final bool hasEstimate;
  double? get knownPlanned => recordedSum(planned.map((e) => e.amount));
  double? get projected => hasEstimate
      ? recordedSum(estimated.map((e) => e.amount)) ?? 0.0 : null;
}

/// Empty and wholly unpriced groups remain unknown. Zero is a recorded value.
double? recordedSum(Iterable<double?> amounts) {
  double? result;
  for (final amount in amounts.whereType<double>()) {
    if (!amount.isFinite || amount < 0) throw ArgumentError('Invalid cost.');
    result = (result ?? 0.0) + amount;
    if (!result.isFinite) throw RangeError('Cost overflow.');
  }
  return result;
}

double? economicRatio(double? amount, num? divisor) {
  if (amount == null || divisor == null || divisor <= 0) return null;
  final value = amount / divisor;
  return value.isFinite ? value : null;
}

class CurrencyMaintenanceCosts {
  CurrencyMaintenanceCosts({
    required this.currency,
    required this.total,
    required this.average,
    required this.parts,
    required this.periodTotal,
    required this.perHour,
    required this.perSession,
    required this.hoursPerUnit,
    required this.trend,
    required this.change,
    required Map<int, double> yearly,
    required Map<({int year, int month}), double> monthlyTotals,
    required Map<MachineMaintenanceType, double> byType,
    required List<CostPoint> monthly,
    required List<CostEvent> actual,
    required List<CostProjection> scenarios,
  }) : yearly = Map.unmodifiable(yearly),
       monthlyTotals = Map.unmodifiable(monthlyTotals),
       byType = Map.unmodifiable(byType),
       monthly = List.unmodifiable(monthly),
       actual = List.unmodifiable(actual),
       scenarios = List.unmodifiable(scenarios);

  final String currency;
  final double? total, average, parts, periodTotal;
  final double? perHour, perSession, hoursPerUnit;
  final CostTrend trend;
  final double? change;
  final Map<int, double> yearly;
  final Map<({int year, int month}), double> monthlyTotals;
  final Map<MachineMaintenanceType, double> byType;
  final List<CostPoint> monthly;
  final List<CostEvent> actual;
  final List<CostProjection> scenarios;
}

class MachineCostAnalysis {
  MachineCostAnalysis({
    required Map<String, CurrencyMaintenanceCosts> currencies,
    required this.unpricedCompleted,
    required this.unpricedInPeriod,
    required this.unpricedPlanned,
    required this.missingPartsCosts,
  }) : currencies = Map.unmodifiable(currencies);

  final Map<String, CurrencyMaintenanceCosts> currencies;
  final int unpricedCompleted, unpricedInPeriod, unpricedPlanned, missingPartsCosts;
  bool get missingCosts => unpricedCompleted > 0 || unpricedPlanned > 0 ||
      missingPartsCosts > 0 || !currencies.values.any((c) => c.total != null);
}
