import 'package:flutter/material.dart';
import '../../machine_intelligence/widget/machine_widgets.dart' show MachinePanel;
import '../controller/coach_assistant_controller.dart';
import '../model/assistant_chat.dart';
import '../model/coach_assistant_context.dart';
import '../model/coach_daily_briefing.dart';
import '../model/coach_recommendation.dart';
import '../widget/assistant_widgets.dart';
import 'assistant_chat_page.dart';

class CoachAssistantPage extends StatelessWidget {
  const CoachAssistantPage(this.c, {super.key});
  final CoachAssistantController c;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(ca.caTitle), actions: [
      IconButton(tooltip: ca.caRefresh, onPressed: c.refresh,
          icon: const Icon(Icons.refresh)),
    ]),
    body: SafeArea(child: AssistantGuard(c, RefreshIndicator(
      onRefresh: c.refresh,
      child: ListView(physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16), children: [
          FilledButton.icon(onPressed: () => assistantPush(context, AssistantChatPage(c)),
            icon: const Icon(Icons.auto_awesome), label: Text(ca.caAsk)),
          const SizedBox(height: 16),
          BriefingBuilder(c, (report) => _Report(c, report)),
          const SizedBox(height: 16),
          AssistantPrompts(c, (prompt) {
            c.send(prompt);
            assistantPush(context, AssistantChatPage(c));
          }),
        ]),
    ))),
  );
}

class _Report extends StatelessWidget {
  const _Report(this.c, this.data);
  final CoachAssistantController c;
  final CoachDailyBriefing data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gym = data.capacity;
    final current = gym?.current;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      MachinePanel(ca.caBrief, [
        Text(ca.caStamp(data.reference), style: theme.textTheme.bodySmall),
        if (data.scope.isDemo) Text(ca.miDemo),
        BriefingMetrics(c, data),
        if (data.gaps.isNotEmpty) Text(ca.caPartial),
      ], icon: Icons.today_outlined),
      const SizedBox(height: 16),
      Text(ca.caPriority, style: theme.textTheme.titleMedium),
      ValueListenableBuilder<RecommendationCategory?>(
        valueListenable: c.category,
        builder: (_, filter, _) {
          final items = filter == null ? data.recommendations : data.category(filter);
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SingleChildScrollView(scrollDirection: Axis.horizontal, child: Row(children: [
              for (final category in [null, ...RecommendationCategory.values])
                Padding(padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(selected: filter == category, showCheckmark: false,
                    label: Text(category == null ? ca.caAll : ca.caCategories[category.index]),
                    onSelected: (_) => c.category.value = category)),
            ])),
            if (items.isEmpty) Text(ca.caEmpty),
            for (final item in items.take(4)) _Review(c, item),
            if (items.length > 4) ExpansionTile(
              title: Text(ca.caCount(items.length - 4, ca.miMore)),
              children: [for (final item in items.skip(4)) _Review(c, item)]),
          ]);
        }),
      const SizedBox(height: 12),
      for (final section in [
        (ca.aiTitle, AssistantCategory.athlete,
          data.recommendations.where((r) => r.target.memberId != null)),
        (ca.miTitle, AssistantCategory.machine,
          data.recommendations.where((r) => r.target.machineId != null)),
        (ca.caMaintenance, AssistantCategory.machine, data.maintenance),
      ])
        ExpansionTile(title: Text(section.$1), children: [
          if (section.$3.isEmpty) Text(ca.caEmpty),
          for (final r in section.$3) _Review(c, r),
          TextButton(onPressed: () => openAnalysis(context, c, section.$2),
            child: Text(ca.miDetails)),
        ]),
      const SizedBox(height: 16),
      MachinePanel(ca.caOccupancy, [
        if (current?.ratio case final ratio?) ...[
          Text(ca.miPair(ca.caCurrent, ca.formatPercentage(ratio * 100)),
              style: theme.textTheme.titleLarge),
          LinearProgressIndicator(value: ratio.clamp(0.0, 1.0)),
          Text(ca.caStamp(current!.updatedAt)),
        ] else Text(ca.miMissing),
        if (gym?.available case final available?)
          Text(ca.coachChatMetric('available', ca.formatNumber(available))),
        if (gym?.today == null) Text(ca.caNoHours)
        else Wrap(spacing: 6, children: [
          for (final point in gym!.today!.points)
            Chip(label: Text(ca.miPair(ca.caHour(point.hour),
                ca.formatPercentage(point.gymPercent)))),
        ]),
        TextButton(onPressed: () => openAnalysis(context, c, AssistantCategory.gym),
            child: Text(ca.miDetails)),
      ], icon: Icons.groups_outlined),
    ]);
  }
}

class _Review extends StatelessWidget {
  const _Review(this.c, this.item);
  final CoachAssistantController c;
  final CoachRecommendation item;

  @override
  Widget build(BuildContext context) {
    final target = item.target;
    final member = target.memberId;
    final machine = target.machineId;
    final evidence = item.evidence.first;
    final group = evidence.detail.parameters['groupId'];
    final subject = member != null ? c.memberName(member) ?? member :
        machine != null ? ca.miPair(c.machineName(machine) ?? ca.miTitle, machine) :
        group is String ? group : ca.caSources[evidence.source.index];
    final category = member != null || evidence.source == BriefingSource.athletes
        ? AssistantCategory.athlete
        : machine != null || evidence.source == BriefingSource.machines
            ? AssistantCategory.machine : AssistantCategory.gym;
    final scheme = Theme.of(context).colorScheme;
    final urgent = item.priority == ReviewPriority.urgentTechnical;
    final intent = switch (item.category) {
      RecommendationCategory.maintenance => ChatIntent.maintenance,
      RecommendationCategory.maintenanceCost => ChatIntent.costs,
      RecommendationCategory.risk => ChatIntent.risk,
      RecommendationCategory.fault => ChatIntent.faults,
      _ => null,
    };
    return Card(clipBehavior: Clip.antiAlias, child: InkWell(
      onTap: () => openAnalysis(context, c, category,
          member: member, machine: machine, intent: intent),
      child: Padding(padding: const EdgeInsets.all(14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(urgent ? Icons.warning_amber_rounded : Icons.insights,
                color: urgent ? scheme.error : scheme.primary),
            const SizedBox(width: 8),
            Expanded(child: Text(ca.caPriorities[item.priority.index],
                style: Theme.of(context).textTheme.labelLarge)),
            const Icon(Icons.chevron_right),
          ]),
          const SizedBox(height: 6),
          Text(subject, style: Theme.of(context).textTheme.titleSmall),
          Text(ca.caReason(item.reason)),
          if (item.kind == EvidenceKind.forecast) Text(ca.caForecast),
          Text(ca.miPair(ca.caCoverage[item.coverage.index],
              ca.caStamp(evidence.analyzedAt)), style: Theme.of(context).textTheme.bodySmall),
        ])),
    ));
  }
}
