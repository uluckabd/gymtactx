import '../../../product/language/app_strings.dart';
import 'coach_assistant_context.dart';

enum AssistantResponseType { summary, findings, recommendation, error }

typedef AssistantTextResolver = String Function(
  AppStrings strings,
  String code,
  Map<String, Object> parameters,
);

final class AssistantText {
  AssistantText(this.code, [Map<String, Object> parameters = const {}])
      : parameters = Map.unmodifiable(parameters);

  final String code;
  final Map<String, Object> parameters;

  String resolve(AppStrings strings, AssistantTextResolver resolver) =>
      resolver(strings, code, parameters);
}

typedef AssistantSourceRef = ({AssistantCategory source, String recordId});

final class CoachAssistantResponse {
  CoachAssistantResponse({
    required this.id,
    required this.type,
    required this.category,
    required this.summary,
    required this.coverage,
    required this.analyzedAt,
    required this.scope,
    this.issue,
    Iterable<AssistantText> findings = const [],
    Iterable<AssistantText> recommendations = const [],
    Iterable<AssistantSourceRef> sources = const [],
  })  : findings = List.unmodifiable(findings),
        recommendations = List.unmodifiable(recommendations),
        sources = List.unmodifiable(sources) {
    scope.check();
  }

  final String id;
  final AssistantResponseType type;
  final AssistantCategory category;
  final AssistantText summary;
  final List<AssistantText> findings, recommendations;
  final List<AssistantSourceRef> sources;
  final AssistantCoverage coverage;
  final DateTime analyzedAt;
  final CoachAssistantScope scope;
  final AssistantIssue? issue;
  bool get isDemo => scope.isDemo;
  bool get active => scope.active;
}
