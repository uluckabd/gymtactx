import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../controller/coach_assistant_controller.dart';
import '../model/assistant_chat.dart';
import '../widget/assistant_response_card.dart';
import '../widget/assistant_widgets.dart';

class AssistantChatPage extends StatefulWidget {
  const AssistantChatPage(this.controller, {super.key});
  final CoachAssistantController controller;
  @override
  State<AssistantChatPage> createState() => _AssistantChatPageState();
}

class _AssistantChatPageState extends State<AssistantChatPage> {
  CoachAssistantController get c => widget.controller;
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    c.conversation.addListener(_scrollToLatest);
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _scroll.jumpTo(0);
      } else {
        _scroll.animateTo(0, duration: AppAnimationDuration.normal, curve: Curves.easeOut);
      }
    });
  }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty || !c.active || c.conversation.value.pending != null) return;
    _input.clear();
    c.send(text);
  }

  @override
  void dispose() {
    c.conversation.removeListener(_scrollToLatest);
    _scroll.dispose();
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(ca.caChat), actions: [
        IconButton(tooltip: ca.caNew, onPressed: () {
          if (!c.active) return;
          _input.clear();
          c.resetChat();
        }, icon: const Icon(Icons.edit_square)),
      ]),
      body: SafeArea(child: AssistantGuard(c, Column(children: [
        Padding(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(c.service.scope.isDemo ? ca.miPair(ca.caLocal, ca.miDemo) :
              ca.caLocal, style: theme.textTheme.bodySmall)),
        Expanded(child: ValueListenableBuilder<ConversationState>(
          valueListenable: c.conversation,
          builder: (_, state, _) {
            final waiting = state.pending != null;
            if (state.messages.isEmpty && !waiting && state.retry == null) {
              return ListView(padding: const EdgeInsets.all(16), children: [
                Icon(Icons.auto_awesome, size: 42, color: theme.colorScheme.primary),
                const SizedBox(height: 20),
                AssistantPrompts(c, c.send),
              ]);
            }
            final count = state.messages.length;
            return Semantics(label: ca.caHistory, child: ListView.builder(
              controller: _scroll, reverse: true,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(12),
              itemCount: count + 1,
              itemBuilder: (_, i) {
                if (i == 0) {
                  return Column(children: [
                    if (state.pending case final text?) ...[
                      _UserBubble(text),
                      Semantics(liveRegion: true, child: Text(ca.caThinking)),
                      const SizedBox(height: 8),
                      const LinearProgressIndicator(),
                    ],
                    if (state.retry case final text?)
                      OutlinedButton.icon(onPressed: () => c.send(text),
                          icon: const Icon(Icons.refresh), label: Text(ca.coachDashboardRetry)),
                  ]);
                }
                final message = state.messages[count - i];
                return Padding(key: ValueKey(message.id),
                  padding: const EdgeInsets.only(bottom: 12),
                  child: message.role == ChatRole.user
                      ? _UserBubble(message.text!)
                      : AssistantResponseCard(c, message,
                          i == 1 && !waiting ? c.send : null));
              },
            ));
          })),
        Material(color: theme.colorScheme.surfaceContainerLow, child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: TextFormField(
              controller: _input, minLines: 1, maxLines: 4,
              maxLength: 1000, keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(hintText: ca.caInput, counterText: '',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(20))),
            )),
            const SizedBox(width: 6),
            ValueListenableBuilder<ConversationState>(
              valueListenable: c.conversation,
              builder: (_, state, _) => ValueListenableBuilder<TextEditingValue>(
                valueListenable: _input,
                builder: (_, value, _) => IconButton.filled(
                    tooltip: ca.caSend, icon: const Icon(Icons.arrow_upward_rounded),
                    onPressed: state.pending != null || value.text.trim().isEmpty ? null : _send),
              )),
          ]),
        )),
      ]))),
    );
  }
}

class _UserBubble extends StatelessWidget {
  const _UserBubble(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Align(alignment: Alignment.centerRight, child: Container(
      margin: const EdgeInsets.only(left: 32, bottom: 4),
      padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
      decoration: BoxDecoration(color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(18)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Flexible(child: Text(text, style: TextStyle(color: scheme.onPrimaryContainer))),
        IconButton(tooltip: ca.caCopy, color: scheme.onPrimaryContainer,
            onPressed: () => Clipboard.setData(ClipboardData(text: text)),
            icon: const Icon(Icons.copy_outlined, size: 18)),
      ]),
    ));
  }
}
