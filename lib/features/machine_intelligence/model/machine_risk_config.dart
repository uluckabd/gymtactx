import 'machine_risk_assessment.dart';

enum RiskGroup { intensity, growth, exposure, longUse, faults, recurrence,
  faultTrend, operatingLife, serviceDue, regularity, parts, outage, repair }

typedef RiskRule = ({RiskGroup group, double threshold, bool inverse});

/// Heuristic review indicators only. No probability or empirical calibration.
/// Direct factors saturate at threshold. Inverse factors fall to zero there.
class MachineRiskConfig {
  MachineRiskConfig({
    Map<RiskGroup, double> weights = const {},
    Map<RiskFactor, double> thresholds = const {},
    this.increase = 1.2,
    this.decrease = 0.8,
    this.delay = const Duration(days: 7),
    this.minSessions = 10,
    this.maxAge = const Duration(days: 7),
    this.moderate = 30,
    this.high = 55,
    this.critical = 75,
    this.version = 'rules-1',
  }) : weights = Map.unmodifiable({...defaults, ...weights}),
       thresholds = Map.unmodifiable(thresholds) {
    if (this.weights.values.any((v) => !v.isFinite || v < 0) ||
        !this.weights.values.fold<double>(0, (a, b) => a + b).isFinite ||
        thresholds.values.any((v) => !v.isFinite || v <= 0) ||
        !increase.isFinite || increase <= 1 || !(decrease > 0 && decrease < 1) ||
        delay <= Duration.zero || minSessions < 1 || maxAge.isNegative ||
        !(0 < moderate && moderate < high && high < critical && critical <= 100) ||
        version.trim().isEmpty) {
      throw ArgumentError('Invalid risk configuration.');
    }
  }

  final Map<RiskGroup, double> weights;
  final Map<RiskFactor, double> thresholds;
  final double increase, decrease, moderate, high, critical;
  final Duration delay, maxAge;
  final int minSessions;
  final String version;

  static const defaults = {
    RiskGroup.intensity: 10.0, RiskGroup.growth: 6.0,
    RiskGroup.exposure: 4.0, RiskGroup.longUse: 4.0,
    RiskGroup.faults: 10.0, RiskGroup.recurrence: 12.0,
    RiskGroup.faultTrend: 6.0, RiskGroup.operatingLife: 6.0,
    RiskGroup.serviceDue: 16.0, RiskGroup.regularity: 4.0,
    RiskGroup.parts: 4.0, RiskGroup.outage: 12.0, RiskGroup.repair: 6.0,
  };

  RiskRule rule(RiskFactor factor) {
    // Usage is hours/day, growth is fractional, durations use the named unit.
    final (group, limit) = switch (factor) {
      RiskFactor.usage7 || RiskFactor.usage30 || RiskFactor.usage90 =>
        (RiskGroup.intensity, 8.0),
      RiskFactor.usageGrowth => (RiskGroup.growth, 0.5),
      RiskFactor.cumulativeHours => (RiskGroup.exposure, 2000.0),
      RiskFactor.longSessionRate => (RiskGroup.longUse, 0.5),
      RiskFactor.reportsPerMonth => (RiskGroup.faults, 3.0),
      RiskFactor.repeatedCategory || RiskFactor.repeatsAfterService =>
        (RiskGroup.recurrence, 3.0),
      RiskFactor.reportGrowth => (RiskGroup.faultTrend, 1.0),
      RiskFactor.operatingInterval || RiskFactor.mtbfHours =>
        (RiskGroup.operatingLife, 500.0),
      RiskFactor.hoursSinceService => (RiskGroup.serviceDue, 500.0),
      RiskFactor.overdueDays => (RiskGroup.serviceDue, 30.0),
      RiskFactor.limitRatio => (RiskGroup.serviceDue, 1.0),
      RiskFactor.serviceAge => (RiskGroup.serviceDue, 180.0),
      RiskFactor.irregularity => (RiskGroup.regularity, 0.5),
      RiskFactor.repeatedParts => (RiskGroup.parts, 3.0),
      RiskFactor.downtimeRatio => (RiskGroup.outage, 0.1),
      RiskFactor.availability => (RiskGroup.outage, 1.0),
      RiskFactor.resolutionHours || RiskFactor.mttrHours =>
        (RiskGroup.repair, 48.0),
    };
    return (
      group: group,
      threshold: thresholds[factor] ?? limit,
      inverse: group == RiskGroup.operatingLife || factor == RiskFactor.availability,
    );
  }
}
