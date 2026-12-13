import '../model/machine_cost_analysis.dart';
import '../model/machine_economic_analysis.dart';
import '../model/machine_fault_analysis.dart';
import '../model/machine_maintenance_analysis.dart';
import '../model/machine_risk_assessment.dart';
import '../model/machine_usage_analysis.dart';
import 'machine_cost_analyzer.dart';

class MachineEfficiencyAnalyzer {
  const MachineEfficiencyAnalyzer(this.costAnalyzer);
  final MachineCostAnalyzer costAnalyzer;

  MachineEconomicAnalysis analyze({
    required MachineMaintenanceAnalysis maintenance,
    required MachineFaultAnalysis faults,
    required MachineRiskForecast forecast,
    MachineEconomicProfile? profile,
  }) {
    final costs = costAnalyzer.analyze(maintenance, faults, forecast, profile: profile);
    final reasons = <MachineReviewReason>{};
    final usage = faults.usage;
    final hours = usage.dailyAverage?.inMicroseconds;
    final daily = hours == null ? null : hours / 3600000000;
    final low = profile?.lowHoursPerDay;
    final high = profile?.highHoursPerDay;
    if (daily != null && low != null && daily < low) {
      reasons.add(MachineReviewReason.lowUsage);
    }
    if (daily != null && high != null && daily >= high &&
        usage.daily.length >= 7 &&
        usage.daily.where((d) => (d.usage?.inMicroseconds ?? 0) > 0).length >=
            usage.daily.length * 0.7) {
      reasons.add(MachineReviewReason.regularIntensive);
    }
    if (usage.comparison.trend == MachineUsageTrend.decreasing) {
      reasons.add(MachineReviewReason.decliningUsage);
    }

    final priced = costs.currencies[profile?.currencyCode];
    final benchmark = profile?.highCostPerService;
    if (priced != null && benchmark != null) {
      final highBills = priced.actual.where((event) => event.amount! >= benchmark);
      if (highBills.isNotEmpty) reasons.add(MachineReviewReason.highCost);
      if (highBills.length >= 2) reasons.add(MachineReviewReason.repeatedHighCost);
    }
    final episodes = faults.downtime.episodes;
    final frequent = profile?.frequentOutages;
    final long = profile?.longOutage;
    if (frequent != null && episodes.length >= frequent) {
      reasons.add(MachineReviewReason.frequentDowntime);
    }
    if (long != null && episodes.any((e) => e.duration >= long)) {
      reasons.add(MachineReviewReason.longOutage);
    }
    if (faults.recurring.isNotEmpty) reasons.add(MachineReviewReason.recurringFaults);
    if (faults.events.any((event) => event.repeatedAfterMaintenance)) {
      reasons.add(MachineReviewReason.recurrenceAfterService);
    }

    final start = profile?.commissionedAt;
    final age = start == null || start.isAfter(maintenance.asOf)
        ? null : maintenance.asOf.difference(start);
    final life = profile?.expectedLife;
    if (age != null && life != null && age >= life) {
      reasons.add(MachineReviewReason.expectedLifeReached);
    }
    final categories = <MachinePerformance>{
      if (reasons.contains(MachineReviewReason.highCost)) MachinePerformance.highCost,
      if (reasons.contains(MachineReviewReason.frequentDowntime))
        MachinePerformance.frequentDowntime,
      if (reasons.contains(MachineReviewReason.recurringFaults) ||
          reasons.contains(MachineReviewReason.recurrenceAfterService))
        MachinePerformance.recurringFaults,
    };
    if (reasons.contains(MachineReviewReason.longOutage) &&
        !categories.contains(MachinePerformance.frequentDowntime)) {
      categories.add(MachinePerformance.technicalReview);
    }
    final lifeReached = reasons.contains(MachineReviewReason.expectedLifeReached);
    final MachinePerformance performance;
    if (categories.length + (lifeReached ? 1 : 0) > 1) {
      performance = MachinePerformance.priorityReview;
    } else if (categories.isNotEmpty) {
      performance = categories.first;
    } else if (lifeReached) {
      performance = MachinePerformance.technicalReview;
    } else if (reasons.contains(MachineReviewReason.regularIntensive)) {
      performance = MachinePerformance.regularIntensive;
    } else if (reasons.contains(MachineReviewReason.lowUsage)) {
      performance = MachinePerformance.lowUsage;
    } else if (daily == null || low == null || high == null) {
      performance = MachinePerformance.insufficient;
    } else {
      performance = MachinePerformance.normal;
    }

    return MachineEconomicAnalysis(
      maintenance: maintenance, faults: faults, forecast: forecast,
      costs: costs, reasons: reasons, profile: profile, performance: performance,
      renewal: (
        age: age, expectedLife: life,
        lifeRatio: economicRatio(age?.inMicroseconds.toDouble(), life?.inMicroseconds),
        currency: profile?.currencyCode, purchaseCost: profile?.purchaseCost,
        replacementCost: profile?.replacementCost,
        recordedToPurchase: economicRatio(priced?.total, profile?.purchaseCost),
        recordedToReplacement: economicRatio(priced?.total, profile?.replacementCost),
      ),
    );
  }
}
