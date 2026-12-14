import 'dart:async';

import '../model/assistant_chat.dart';
import '../model/coach_assistant_context.dart';

final class AssistantSummaryInput {
  AssistantSummaryInput(this.intent, this.coverage, Iterable<ChatValue> values,
      this.cancelled)
      : values = List.unmodifiable(values.take(12));

  final ChatIntent intent;
  final AssistantCoverage coverage;
  final List<ChatValue> values;
  final Future<void> cancelled;
  int get schemaVersion => 1;
}

/// A provider cannot supply arbitrary routes, actions, record IDs or metrics.
typedef AssistantExplanation = ({ChatIntent intent, String modelVersion});

abstract interface class AssistantProvider {
  Future<AssistantExplanation> explain(AssistantSummaryInput input);
}

/// Local read-only tools are selected by the router, never by provider text.
abstract interface class AssistantAnalysisTool {
  ChatQuery get query;
  Future<void> load();
  AssistantSummaryInput summary(Future<void> cancelled);
}

final class RuleBasedAssistantProvider implements AssistantProvider {
  const RuleBasedAssistantProvider();

  @override
  Future<AssistantExplanation> explain(AssistantSummaryInput input) async =>
      (intent: input.intent, modelVersion: 'local-rules-v1');
}
