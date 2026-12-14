import '../../gym_inventory/widget/gym_machine_status.dart';
import '../../machine_intelligence/model/gym_machine_economic_summary.dart';
import '../../machine_intelligence/model/machine_economic_analysis.dart';
import '../../machine_intelligence/model/machine_maintenance_analysis.dart';
import '../../machine_intelligence/model/machine_maintenance_record.dart';
import '../../machine_intelligence/model/machine_risk_assessment.dart';
import '../../machine_intelligence/model/machine_usage_analysis.dart';
import '../model/coach_assistant_context.dart';
import '../model/coach_machine_evaluation.dart';
import 'coach_assistant_adapters.dart';

final class CoachMachineAnalysisAdapter {
  CoachMachineAnalysisAdapter(this.source, this.scope);

  final IntelligenceAssistantMachines source;
  final CoachAssistantScope scope;

  Future<MachineEvaluation?> machine(String id) => source.withSummary(scope, (_) {
    final item = source.controller.find(id);
    if (item == null || id.trim().isEmpty) return null;
    return _evaluate(item, _openFaults()[id] ?? const []);
  });

  Map<String, List<String>> _openFaults() {
    final byMachine = <String, List<String>>{};
    for (final fault in source.controller.faults.faults) {
      if (!fault.isResolved && fault.gymId == scope.gymId) {
        (byMachine[fault.machineId] ??= []).add(fault.id);
      }
    }
    return byMachine;
  }

  Future<CoachMachineOverview> overview() => source.withSummary(scope, (summary) {
    final open = _openFaults();
    return CoachMachineOverview(
      scope: scope,
      period: summary.period,
      machines: {
        for (final item in summary.machines)
          item.machineId: _evaluate(item, open[item.machineId] ?? const []),
      },
      recordedTotals: summary.totals,
      periodTotals: summary.periodTotals,
      usageRanking: summary.rank(MachineComparison.usageHours),
      faultRanking: summary.rank(MachineComparison.faultsPer30Days),
      downtimeRanking: summary.rank(MachineComparison.downtimeHours),
      costRankings: Map.unmodifiable({
        for (final currency in summary.periodTotals.keys)
          currency: summary.rank(MachineComparison.recordedCost, currency: currency),
      }),
    );
  });

  MachineEvaluation _evaluate(MachineEconomicAnalysis item, List<String> open) {
    final controller = source.controller;
    final id = item.machineId;
    final history = controller.history(id);
    final risk = item.risk;
    final score = risk.score;
    final plan = item.maintenance;
    final status = controller.store.inventory.getMachine(id)!.status;
    if (history.gymId != scope.gymId || history.isDemo != scope.isDemo ||
        history.machineId != id || risk.machineId != id ||
        risk.gymId != scope.gymId || risk.isDemo != scope.isDemo ||
        risk.status != status || item.gymId != scope.gymId ||
        item.isDemo != scope.isDemo) {
      throw StateError('Inconsistent machine analysis');
    }
    final previous = item.forecast.history.reversed.where((p) =>
        p.kind == RiskPointKind.historical && p.date.isBefore(risk.asOf) &&
        p.score?.value != null).firstOrNull;
    final change = _delta(score.value, previous?.score?.value);
    final outlook = <RiskPeriod, IndicatorOutlook>{
      for (final period in RiskPeriod.values) period: _outlook(item, period),
    };
    final overdue = {
      for (final r in plan.records)
        if (r.isOverdue(risk.asOf)) r.id,
    };
    final blocked = risk.awaitingRelease || status != GymMachineStatus.active ||
        open.isNotEmpty || risk.openFault;
    final priority = blocked || item.reviewRecommended || risk.overdue ||
        overdue.isNotEmpty || plan.priority == MaintenancePriority.priorityReview ||
        plan.priority == MaintenancePriority.awaitingIntervention ||
        plan.priority == MaintenancePriority.overdue ||
        score.actions.contains(RiskAction.technicalReview) ||
        score.level == MachineRiskLevel.high || score.level == MachineRiskLevel.critical;
    final incomplete = score.quality != RiskDataQuality.adequate ||
        score.value == null || !plan.sufficientData || item.costs.missingCosts ||
        item.usage.current.coverage != MachineUsageCoverage.complete ||
        item.faults.gaps.isNotEmpty || item.availability == null ||
        item.performance == MachinePerformance.insufficient;
    final groups = <MachineGroup>{
      switch (status) {
        GymMachineStatus.active => MachineGroup.active,
        GymMachineStatus.faulty => MachineGroup.faulty,
        GymMachineStatus.underMaintenance => MachineGroup.underMaintenance,
      },
      if (open.isNotEmpty || risk.openFault) MachineGroup.openFault,
      if (priority) MachineGroup.priorityReview,
      if (risk.upcoming || plan.priority == MaintenancePriority.upcoming)
        MachineGroup.upcoming,
      if (risk.overdue || overdue.isNotEmpty ||
          plan.priority == MaintenancePriority.overdue) MachineGroup.overdue,
      if (change != null && change > 0) MachineGroup.risingIndicator,
      if (outlook.values.any((p) => (p.changeFromNow ?? 0) > 0))
        MachineGroup.projectedRise,
      if (item.faults.recurring.isNotEmpty ||
          item.reasons.contains(MachineReviewReason.recurringFaults))
        MachineGroup.recurringFaults,
      if (item.reasons.contains(MachineReviewReason.frequentDowntime) ||
          item.reasons.contains(MachineReviewReason.longOutage))
        MachineGroup.highDowntime,
      if (incomplete) MachineGroup.insufficientData,
    };
    return (
      scope: scope,
      machineId: id,
      asOf: risk.asOf,
      status: status,
      groups: Set<MachineGroup>.unmodifiable(groups),
      priority: blocked ? TechnicalPriority.awaitingIntervention
          : priority ? TechnicalPriority.priority
          : risk.upcoming || item.faults.recurring.isNotEmpty || (change ?? 0) > 0
              ? TechnicalPriority.review : TechnicalPriority.routine,
      coverage: incomplete ? AssistantCoverage.partial : AssistantCoverage.sufficient,
      transitions: List<StatusTransition>.unmodifiable([
        for (final r in history.statusRecords)
          if (r.machineId == id && r.gymId == scope.gymId &&
              r.isDemo == scope.isDemo && !r.changedAt.isAfter(risk.asOf))
            (id: r.id, at: r.changedAt, from: r.previousStatus, to: r.newStatus),
      ]),
      usage: item.usage.totalUsage,
      intenseDays: item.usage.intenseDays,
      utilization: item.utilization,
      usageTrend: item.usage.comparison.trend,
      performance: item.performance,
      availability: item.availability,
      downtime: item.faults.downtime.total,
      frequency: item.faults.frequency,
      openFaultIds: List<String>.unmodifiable(open),
      faultHistory: List.unmodifiable([
        for (final e in item.faults.events)
          (id: e.id, at: e.reportedAt, category: e.category.name),
      ]),
      recurrences: List.unmodifiable([
        for (final r in item.faults.recurring)
          (category: r.category.name, repeats: r.repeatCount, afterService: r.afterMaintenance),
      ]),
      maintenancePriority: plan.priority,
      recommendedAt: plan.recommendedAt,
      nextPlannedAt: plan.nextPlannedAt,
      scheduled: List<AssistantMaintenance>.unmodifiable([
        for (final r in plan.records)
          if (r.status == MachineMaintenanceStatus.scheduled)
            (id: r.id, scheduledAt: r.scheduledAt),
      ]),
      overdueIds: Set<String>.unmodifiable(overdue),
      serviceRecordIds: Set<String>.unmodifiable({
        if (plan.completed.lastOrNull case final last?) last.id,
        for (final r in plan.records)
          if (r.status == MachineMaintenanceStatus.inProgress) r.id,
      }),
      recordedCosts: Map<String, double>.unmodifiable({
        for (final c in item.costs.currencies.values)
          if (c.total case final total?) c.currency: total,
      }),
      costRecordIds: Set<String>.unmodifiable({
        for (final c in item.costs.currencies.values)
          for (final event in c.actual)
            if (event.recordId case final recordId?) recordId,
      }),
      indicator: score.value,
      quality: score.quality,
      previousAt: previous?.date,
      observedChange: change,
      outlook: Map<RiskPeriod, IndicatorOutlook>.unmodifiable(outlook),
      reasons: Set<String>.unmodifiable({
        'risk.${score.level.name}',
        'maintenance.${plan.priority.name}',
        for (final reason in plan.reasons) 'plan.${reason.name}',
        for (final reason in item.reasons) 'performance.${reason.name}',
        for (final gap in score.gaps) 'gap.${gap.name}',
      }),
      actions: score.actions,
    );
  }

  double? _delta(double? value, double? base) =>
      value == null || base == null ? null : value - base;

  IndicatorOutlook _outlook(MachineEconomicAnalysis item, RiskPeriod period) {
    final date = item.risk.asOf.toUtc().add(Duration(days: period.days));
    MachineRiskPoint? point(RiskScenario scenario) =>
        item.forecast.series[scenario]?.where((p) =>
            p.kind == RiskPointKind.projected &&
            p.date.isAtSameMomentAs(date)).firstOrNull;
    final current = point(RiskScenario.current);
    final blocked = item.risk.awaitingRelease || current?.requiresRelease == true;
    final baseline = blocked ? null : current?.score?.value;
    final planned = item.maintenance.nextPlannedAt;
    final applicable = !blocked && planned != null && !planned.isAfter(date);
    final done = applicable ? point(RiskScenario.maintenanceDone)?.score?.value : null;
    return (
      date: date,
      baseline: baseline,
      changeFromNow: _delta(baseline, item.risk.score.value),
      maintenanceDone: done,
      changeAgainstBaseline: _delta(done, baseline),
      maintenanceDelayed: applicable
          ? point(RiskScenario.maintenanceDelayed)?.score?.value : null,
      quality: current?.quality ?? RiskDataQuality.insufficient,
      requiresRelease: blocked,
    );
  }
}
