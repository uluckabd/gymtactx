import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../product/theme/app_card_decoration.dart';
import '../controller/coach_assistant_controller.dart';
import '../model/assistant_chat.dart';
import '../model/coach_assistant_context.dart';
import 'assistant_mini_chart.dart';
import 'assistant_widgets.dart';

class AssistantResponseCard extends StatelessWidget {
  const AssistantResponseCard(this.c, this.message, this.ask, {super.key});
  final CoachAssistantController c;
  final AssistantChatMessage message;
  final ValueChanged<String>? ask;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final q = message.query;
    final intent = q?.intent;
    final success = message.status == ChatStatus.answered;
    final icon = switch (intent) {
      ChatIntent.performance || ChatIntent.comparison || ChatIntent.plateau ||
      ChatIntent.attendance => Icons.fitness_center,
      ChatIntent.machine || ChatIntent.faults => Icons.precision_manufacturing_outlined,
      ChatIntent.risk => Icons.monitor_heart_outlined,
      ChatIntent.maintenance => Icons.build_outlined,
      ChatIntent.occupancy || ChatIntent.equipment => Icons.groups_outlined,
      ChatIntent.costs => Icons.receipt_long_outlined,
      ChatIntent.priorities => Icons.flag_outlined,
      _ => Icons.auto_awesome,
    };
    final source = q?.intent.category;
    final title = message.summary;
    final dates = message.sources.map((s) => s.at).toList()..sort();
    final forecast = message.sources.any((s) => s.forecast);
    final metrics = message.facts;
    final details = [
      for (final f in metrics.skip(3)) f.render(ca),
      for (final item in message.findings)
        if (item.code.startsWith('chat.')) ca.coachChat(item.code, item.parameters),
    ].join('\n');
    String? subject(ChatFact fact) => switch (fact.source.category) {
      AssistantCategory.athlete => c.memberName(fact.source.id),
      AssistantCategory.machine => c.machineName(fact.source.id) == null ? null :
          ca.miPair(c.machineName(fact.source.id)!, fact.source.id),
      AssistantCategory.gym => fact.source.id == c.service.scope.gymId ? ca.caOccupancy : null,
    };
    return Container(
      decoration: AppCardDecoration.outlined(scheme, radius: 20),
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Icon(success ? icon : Icons.info_outline, color: scheme.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(title == null ? ca.miMissing :
              ca.coachChat(title.code, title.parameters),
              style: theme.textTheme.titleMedium)),
          IconButton(tooltip: ca.caCopy, onPressed: () =>
              Clipboard.setData(ClipboardData(text: message.render(ca))), icon: const Icon(Icons.copy_outlined)),
        ]),
        if (success && metrics.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            for (final f in metrics.take(3))
              DecoratedBox(decoration: BoxDecoration(
                  color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(12)),
                child: Padding(padding: const EdgeInsets.all(10), child: Text(
                    f.render(ca, subject: subject(f)),
                    style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSecondaryContainer)))),
          ]),
          const SizedBox(height: 8),
          if (message.series.isNotEmpty || intent == ChatIntent.occupancy)
            RepaintBoundary(child: AssistantMiniChart(message)),
        ],
        if (details.isNotEmpty && message.choices.isEmpty)
          if (metrics.length > 3)
            ExpansionTile(tilePadding: EdgeInsets.zero, title: Text(ca.miMore),
                children: [SelectableText(details)])
          else SelectableText(details),
        for (final choice in message.choices)
          OutlinedButton(onPressed: ask == null ? null : () => ask!(choice.id),
              child: Text(ca.miPair(choice.label, choice.id))),
        if (success && source != null) ...[
          const Divider(),
          Text(ca.miPair(ca.caSource, message.sources.map((s) =>
              ca.caSources[s.category.index]).toSet().join(', ')),
              style: theme.textTheme.bodySmall),
          Text(ca.caStamp(dates.firstOrNull ?? message.date),
              style: theme.textTheme.bodySmall),
          Wrap(spacing: 6, children: [
            if (c.service.scope.isDemo) Text(ca.miDemo),
            if (forecast) Text(ca.caForecast),
            if (message.coverage != null) Text(ca.caCoverage[message.coverage!.index]),
          ]),
          if (q != null && intent != ChatIntent.briefing && intent != ChatIntent.priorities)
            for (final member in [q.member, if (q.other != null) q.other])
              TextButton(onPressed: () => openAnalysis(context, c,
                  intent == ChatIntent.equipment ? AssistantCategory.machine : source,
                  member: member, machine: q.machine, intent: intent),
                  child: Text(member == null ? ca.miDetails :
                      ca.miPair(ca.miDetails, c.memberName(member) ?? member))),
          if (intent == ChatIntent.briefing || intent == ChatIntent.priorities)
            for (final link in message.references.map((s) => (s.category, s.id)).toSet())
              TextButton(onPressed: () => openAnalysis(context, c, link.$1,
                  machine: link.$1 == AssistantCategory.machine ? link.$2 : null,
                  member: link.$1 == AssistantCategory.athlete ? link.$2 : null),
                  child: Text(ca.miPair(ca.miDetails, link.$2))),
          if (ask != null)
            Wrap(spacing: 6, children: [
              for (final f in message.followUps)
                ActionChip(label: Text(ca.coachChat(f.code, f.parameters)),
                    onPressed: () => ask!(ca.coachChat(f.code, f.parameters))),
            ]),
        ],
      ]),
    );
  }
}
