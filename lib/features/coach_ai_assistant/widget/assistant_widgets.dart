import 'package:flutter/material.dart';
import '../../../product/animation/app_page_transition.dart';
import '../../../product/language/app_strings.dart';
import '../../athlete_intelligence/view/coach_athlete_intelligence_page.dart';
import '../../home/widget/gym_occupancy_forecast_card.dart';
import '../../machine_faults/view/machine_faults_page.dart';
import '../../machine_intelligence/view/machine_cost_page.dart';
import '../../machine_intelligence/view/machine_detail_page.dart';
import '../../machine_intelligence/view/machine_forecast_page.dart';
import '../../machine_intelligence/view/machine_intelligence_page.dart';
import '../../machine_intelligence/view/machine_maintenance_page.dart';
import '../controller/coach_assistant_controller.dart';
import '../data/coach_assistant_adapters.dart';
import '../model/assistant_chat.dart';
import '../model/coach_assistant_context.dart';
import '../model/coach_daily_briefing.dart';
import '../model/coach_recommendation.dart';

const ca = AppStrings();

void assistantPush(BuildContext context, Widget page) {
  Navigator.of(context).push(AppPageTransition<void>(page: page));
}

void openAnalysis(BuildContext context, CoachAssistantController c,
    AssistantCategory category, {String? member, String? machine, ChatIntent? intent}) {
  if (!c.active) return;
  Widget? page;
  if (category == AssistantCategory.athlete) {
    final repo = c.athletes?.repository;
    if (repo != null && member == null) {
      page = CoachAthleteIntelligencePage(repo);
    } else if (repo != null && c.athletes!.assignedIds(c.service.scope).contains(member)) {
      final record = repo.members.singleWhere((m) => m.id == member);
      if (repo.allows(record)) page = CoachAthleteDetailPage(repo, record);
    }
  } else if (category == AssistantCategory.machine) {
    final m = c.machines;
    if (intent == ChatIntent.faults && m.faults.isCurrent()) {
      page = MachineFaultsPage(store: m.faults);
    } else if (machine == null) {
      page = MachineIntelligencePage(m);
    } else if (m.find(machine) != null) {
      page = switch (intent) {
        ChatIntent.costs => MachineCostPage(m, machine),
        ChatIntent.risk => MachineForecastPage(m, machine),
        ChatIntent.maintenance => MachineMaintenancePage(m, machine),
        _ => MachineDetailPage(m, machine),
      };
    }
  } else if (c.service.gym case final DashboardAssistantGym source) {
    page = Scaffold(
      appBar: AppBar(title: Text(ca.caOccupancy)),
      body: AssistantGuard(c, ListView(padding: const EdgeInsets.all(16), children: [
        GymOccupancyForecastCard(
          forecasts: source.week(c.service.scope, DateTime.now()), isDemo: true),
      ])),
    );
  }
  if (page != null) {
    assistantPush(context, page);
  } else {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ca.caNoAccess)));
  }
}

class AssistantGuard extends StatelessWidget {
  const AssistantGuard(this.controller, this.child, {super.key});
  final CoachAssistantController controller;
  final Widget child;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: controller.live,
    builder: (_, live, _) => live && controller.active
        ? child : Center(child: Text(ca.aiClosed)),
  );
}

class BriefingBuilder extends StatelessWidget {
  const BriefingBuilder(this.controller, this.builder, {super.key});
  final CoachAssistantController controller;
  final Widget Function(CoachDailyBriefing) builder;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<BriefingState>(
    valueListenable: controller.briefing,
    builder: (_, state, _) => Column(crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.loading) LinearProgressIndicator(semanticsLabel: ca.caThinking),
        if (state.failed || state.data?.sources.values.contains(AssistantCoverage.failed) == true)
          TextButton.icon(onPressed: controller.refresh, icon: const Icon(Icons.refresh),
            label: Text(ca.miPair(ca.miError, ca.coachDashboardRetry))),
        if (state.data case final report?) builder(report),
      ]),
  );
}

class BriefingMetrics extends StatelessWidget {
  const BriefingMetrics(this.c, this.report, {super.key});
  final CoachAssistantController c;
  final CoachDailyBriefing report;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final peak = report.capacity?.today;
    final hours = peak?.peakHours;
    final times = hours?.map(ca.caHour).join(', ');
    String count(BriefingSource source, int n) =>
        switch (report.sources[source]) {
          AssistantCoverage.sufficient || AssistantCoverage.partial => ca.formatNumber(n),
          _ => ca.miUnknown,
        };
    final rows = [
      (Icons.groups_outlined, ca.caAthletes,
        count(BriefingSource.athletes, report.membersToReview.length), AssistantCategory.athlete),
      (Icons.build_outlined, ca.caMachines,
        count(BriefingSource.machines, report.technicalReviews.length), AssistantCategory.machine),
      (Icons.event_outlined, ca.miUpcoming, count(BriefingSource.machines,
          report.maintenance.where((r) => r.reason == 'upcoming').length), AssistantCategory.machine),
      (Icons.schedule, ca.caPeak, times == null || times.isEmpty ? ca.miUnknown :
          ca.miPair(times, ca.formatPercentage(peak!.points.firstWhere(
              (p) => p.hour == hours!.first).gymPercent)), AssistantCategory.gym),
    ];
    return Column(children: [
      for (final row in rows)
        InkWell(onTap: () => openAnalysis(context, c, row.$4),
          child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 48),
            child: Row(children: [
              Icon(row.$1, size: 19, color: theme.colorScheme.primary),
              const SizedBox(width: 10),
              Expanded(flex: 3, child: Text(row.$2)),
              Flexible(flex: 2, child: Align(alignment: Alignment.centerRight,
                child: Text(row.$3, textAlign: TextAlign.end, style: theme.textTheme.titleSmall))),
            ]))),
    ]);
  }
}

class AssistantPrompts extends StatelessWidget {
  const AssistantPrompts(this.c, this.ask, {super.key});
  final CoachAssistantController c;
  final ValueChanged<String> ask;

  @override
  Widget build(BuildContext context) {
    final member = c.athletes?.repository.members.firstOrNull;
    final machine = c.machines.store.inventory.machines.firstOrNull;
    final prompts = [
      ...ca.caPrompts,
      if (member != null) ca.caPerformancePrompt(member.id),
      if (machine != null) ...[
        ca.caMachinePrompt(machine.code), ca.caRiskPrompt(machine.code),
        ca.caCostPrompt(machine.code),
      ],
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(ca.caQuestions, style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 8),
      Wrap(spacing: 6, runSpacing: 4, children: [
        for (final prompt in prompts)
          ActionChip(label: Text(prompt, maxLines: 3, softWrap: true),
              onPressed: () => ask(prompt)),
      ]),
    ]);
  }
}
