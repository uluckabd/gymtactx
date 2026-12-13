import '../model/machine_risk_assessment.dart';
import '../model/machine_risk_config.dart';

class MachineRiskScorer {
  const MachineRiskScorer(this.config);
  final MachineRiskConfig config;

  MachineRiskScore evaluate(
    Map<RiskFactor, double?> values,
    Set<RiskGap> missing, {
    required bool blocked,
    required bool openFault,
  }) {
    final gaps = {...missing};
    final strengths = <RiskFactor, double>{};
    final winners = <RiskGroup, RiskFactor>{};
    // A group spends its budget once, even for complementary measurements
    // (availability and downtime) or overlapping windows (7/30/90 days).
    for (final key in RiskFactor.values) {
      final raw = values[key];
      if (raw == null || !raw.isFinite) continue;
      final rule = config.rule(key);
      final fraction = (raw / rule.threshold).clamp(0.0, 1.0).toDouble();
      final strength = rule.inverse ? 1 - fraction : fraction;
      strengths[key] = strength;
      final prior = winners[rule.group];
      if (config.weights[rule.group]! > 0 &&
          (prior == null || strength > strengths[prior]!)) {
        winners[rule.group] = key;
      }
    }
    final budget = winners.keys.fold<double>(0, (sum, g) => sum + config.weights[g]!);
    if (winners.length < 3 || !winners.containsKey(RiskGroup.intensity)) {
      gaps.add(RiskGap.fewFactors);
    }
    final insufficient = gaps.any(const {
      RiskGap.shortHistory, RiskGap.fewSessions, RiskGap.stale,
      RiskGap.fewFactors,
    }.contains) || (gaps.contains(RiskGap.missingFaults) &&
        gaps.contains(RiskGap.missingMaintenance) &&
        gaps.contains(RiskGap.missingStatus));
    final factors = <RiskFactor, RiskContribution>{};
    var sum = 0.0;
    for (final key in RiskFactor.values) {
      final rule = config.rule(key);
      final weight = winners[rule.group] == key
          ? config.weights[rule.group]! / budget : 0.0;
      final points = insufficient || strengths[key] == null
          ? null : strengths[key]! * weight * 100;
      if (points != null) sum += points;
      factors[key] = (
        value: values[key], threshold: rule.threshold,
        normalizedWeight: weight, points: points,
      );
    }
    final value = insufficient ? null : sum.clamp(0.0, 100.0).toDouble();
    final level = value == null ? MachineRiskLevel.insufficient
        : value >= config.critical ? MachineRiskLevel.critical
        : value >= config.high ? MachineRiskLevel.high
        : value >= config.moderate ? MachineRiskLevel.moderate
        : MachineRiskLevel.low;
    return MachineRiskScore(
      value: value, level: level, factors: factors, gaps: gaps,
      quality: insufficient ? RiskDataQuality.insufficient
          : gaps.isEmpty ? RiskDataQuality.adequate : RiskDataQuality.limited,
      actions: {
        if (insufficient) RiskAction.collectHistory else RiskAction.monitor,
        if (blocked) RiskAction.requireAuthorizedRelease,
        if (blocked || openFault || level.index >= MachineRiskLevel.high.index)
          RiskAction.technicalReview,
        if ((values[RiskFactor.usageGrowth] ?? 0) > 0)
          RiskAction.reviewUsage,
        if ((values[RiskFactor.repeatedCategory] ?? 0) > 0 ||
            (values[RiskFactor.repeatsAfterService] ?? 0) > 0)
          RiskAction.inspectRecurringFaults,
        if ((values[RiskFactor.overdueDays] ?? 0) > 0 ||
            (values[RiskFactor.limitRatio] ?? 0) >= 0.8)
          RiskAction.reviewMaintenance,
      },
    );
  }
}
