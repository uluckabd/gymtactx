import '../model/machine_cost_analysis.dart';
import '../model/machine_fault_analysis.dart';
import '../model/machine_maintenance_analysis.dart';
import '../model/machine_maintenance_record.dart';
import '../model/machine_risk_assessment.dart';
import '../model/machine_usage_analysis.dart';
import 'machine_cost_projector.dart';

class MachineCostAnalyzer {
  const MachineCostAnalyzer(this.projector);
  final MachineCostProjector projector;

  MachineCostAnalysis analyze(
    MachineMaintenanceAnalysis plan,
    MachineFaultAnalysis period,
    MachineRiskForecast forecast, {
    MachineEconomicProfile? profile,
  }) {
    final usage = period.usage;
    final window = usage.current.range;
    final risk = forecast.assessment;
    if (plan.machine.id != usage.machineId || plan.machine.gymId != usage.gymId ||
        plan.faults.usage.isDemo != usage.isDemo || plan.asOf != window.end ||
        risk.asOf != plan.asOf || risk.machineId != usage.machineId ||
        risk.gymId != usage.gymId || risk.isDemo != usage.isDemo ||
        (profile != null && (profile.gymId != usage.gymId ||
            profile.machineId != usage.machineId || profile.isDemo != usage.isDemo))) {
      throw ArgumentError('Incompatible cost analysis scope.');
    }

    final pending = plan.records.where((r) =>
        r.status == MachineMaintenanceStatus.scheduled);
    final currencies = <String>{
      for (final record in [...plan.completed, ...pending])
        if (record.cost != null || record.partsCost != null)
          record.currency!.trim().toUpperCase(),
    };
    final missing = plan.completed.where((r) => r.cost == null).toList();
    int gaps(MachineTimeRange range) => missing.where((r) =>
        !r.completedAt!.isBefore(range.start) && r.completedAt!.isBefore(range.end)).length;
    final missingPeriod = gaps(window);
    final previous = usage.comparison.previous.range;
    final missingPrevious = gaps(previous);
    final results = <String, CurrencyMaintenanceCosts>{};
    for (final currency in currencies) {
      final records = plan.completed.where((r) =>
          r.currency?.trim().toUpperCase() == currency).toList();
      final actual = <CostEvent>[];
      final years = <int, double>{};
      final types = <MachineMaintenanceType, double>{};
      final months = <({int year, int month}), double>{};
      for (final record in records) {
        final amount = record.cost;
        if (amount == null) continue;
        final date = record.completedAt!;
        final local = plan.local(date);
        actual.add((date: date, amount: amount, type: record.type, recordId: record.id));
        years.update(local.year, (n) => n + amount, ifAbsent: () => amount);
        months.update((year: local.year, month: local.month),
            (n) => n + amount, ifAbsent: () => amount);
        types.update(record.type, (n) => n + amount, ifAbsent: () => amount);
      }
      final total = recordedSum(actual.map((e) => e.amount));
      final amount = recordedSum(actual.where((e) =>
          !e.date.isBefore(window.start) && e.date.isBefore(window.end)).map((e) => e.amount));
      final prior = recordedSum(actual.where((e) =>
          !e.date.isBefore(previous.start) && e.date.isBefore(previous.end)).map((e) => e.amount));
      final change = amount != null && prior != null &&
          missingPeriod == 0 && missingPrevious == 0 ? amount - prior : null;
      final trend = change == null ? CostTrend.insufficient :
          change > 0 ? CostTrend.rising : change < 0 ? CostTrend.falling : CostTrend.stable;
      final reliable = usage.current.coverage == MachineUsageCoverage.complete &&
          missingPeriod == 0;
      final hours = reliable ? usage.totalUsage!.inMicroseconds / 3600000000 : null;
      final monthly = <CostPoint>[];
      var cursor = 0;
      for (var i = 0; i < period.monthly.length; i++) {
        final point = period.monthly[i];
        final range = point.range;
        double? recorded;
        while (cursor < actual.length && actual[cursor].date.isBefore(range.end)) {
          final event = actual[cursor++];
          if (!event.date.isBefore(range.start)) {
            recorded = (recorded ?? 0) + event.amount!;
          }
        }
        final missingCount = gaps(range);
        final down = point.downtime;
        monthly.add((
          period: range, recorded: recorded, missing: missingCount,
          usage: point.usage, downtime: down,
          availability: down == null || range.duration == Duration.zero ? null :
              1 - down.inMicroseconds / range.duration.inMicroseconds,
          perSession: missingCount > 0 || i >= period.monthlySessions.length
              ? null : economicRatio(recorded, period.monthlySessions[i]),
        ));
      }
      results[currency] = CurrencyMaintenanceCosts(
        currency: currency, total: total, average: economicRatio(total, actual.length),
        parts: recordedSum(records.map((r) => r.partsCost)),
        periodTotal: amount, perHour: economicRatio(amount, hours),
        perSession: reliable ? economicRatio(amount, usage.sessionCount) : null,
        hoursPerUnit: economicRatio(hours, amount),
        trend: trend, change: change, yearly: years, byType: types,
        monthlyTotals: months, monthly: monthly, actual: actual,
        scenarios: projector.project(plan, forecast, profile, currency),
      );
    }
    return MachineCostAnalysis(
      currencies: results, unpricedCompleted: missing.length,
      unpricedInPeriod: missingPeriod,
      unpricedPlanned: pending.where((r) => r.cost == null).length,
      missingPartsCosts: plan.completed.where((r) =>
          r.replacedParts.isNotEmpty && r.partsCost == null).length,
    );
  }
}
