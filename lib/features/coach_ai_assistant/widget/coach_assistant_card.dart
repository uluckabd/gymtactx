import 'package:flutter/material.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/theme/app_card_decoration.dart';
import '../controller/coach_assistant_controller.dart';
import '../view/assistant_chat_page.dart';
import '../view/coach_assistant_page.dart';
import 'assistant_widgets.dart';

class CoachAssistantCard extends StatelessWidget {
  const CoachAssistantCard(this.controller, {super.key});
  final CoachAssistantController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final card = Container(
      padding: const EdgeInsets.all(16),
      decoration: AppCardDecoration.outlined(scheme, radius: 20).copyWith(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color.alphaBlend(scheme.primary.withValues(alpha: .09),
              scheme.surface), scheme.surface]),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          CircleAvatar(backgroundColor: scheme.primary, foregroundColor: scheme.onPrimary,
              child: const Icon(Icons.auto_awesome_rounded)),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(ca.caTitle, style: theme.textTheme.titleMedium),
            Text(controller.service.scope.isDemo ? ca.miDemo : ca.caBrief,
                style: theme.textTheme.bodySmall),
          ])),
        ]),
        const SizedBox(height: 10),
        BriefingBuilder(controller, (report) => BriefingMetrics(controller, report)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 4, children: [
          FilledButton.icon(icon: const Icon(Icons.chat_bubble_outline),
              label: Text(ca.caAsk), onPressed: () =>
                assistantPush(context, AssistantChatPage(controller))),
          OutlinedButton(onPressed: () =>
              assistantPush(context, CoachAssistantPage(controller)), child: Text(ca.caOpen)),
        ]),
      ]),
    );
    return AssistantGuard(controller, MediaQuery.disableAnimationsOf(context)
        ? card : FadeSlideAnimation(child: card));
  }
}
