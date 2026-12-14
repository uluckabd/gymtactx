import '../../../product/language/app_strings.dart';
import '../../coach/main/model/coach_navigation_tab.dart';
import 'coach_assistant_context.dart';
import 'coach_assistant_response.dart';

enum ChatRole { user, assistant }

enum ChatStatus {
  sent, answered, clarify, memberNotFound, machineNotFound, insufficient,
  failed, denied, unsupported, invalidSession,
}

enum ChatIntent {
  briefing, performance, comparison, plateau, attendance, machine, faults,
  maintenance, risk, costs, occupancy, equipment, priorities, unsupported;

  AssistantCategory get category => switch (this) {
    performance || comparison || plateau || attendance => AssistantCategory.athlete,
    machine || faults || maintenance || risk || costs => AssistantCategory.machine,
    _ => AssistantCategory.gym,
  };
}

enum ChatPeriod { current, today, yesterday, tomorrow, past, future }
enum ChatScenario { baseline, maintained, delayed }

typedef ChatQuery = ({
  ChatIntent intent,
  ChatPeriod period,
  DateTime from,
  DateTime until,
  int? days,
  ChatScenario scenario,
  String? member,
  String? other,
  String? machine,
  String rule,
});

typedef ChatChoice = ({String id, String label});
typedef ChatSource = ({
  AssistantCategory category,
  String id,
  DateTime at,
  bool forecast,
});

/// The provider receives only this allow-listed vocabulary and numeric values.
enum ChatMetric {
  reviews, members, faults, maintenance, sessions, strengthChange, attendance,
  attendanceChange, plateau, usageHours, indicator, projectedIndicator,
  cost, people, capacity, occupancy, forecast, occupied, available, unavailable,
}

typedef ChatValue = ({ChatMetric metric, num value});

enum ChatTrend { strength, risk, cost }

typedef ChatSample = ({DateTime date, double? value});

final class ChatSeries {
  ChatSeries(this.kind, this.id, this.unit, Iterable<ChatSample> values)
      : samples = List.unmodifiable(values);
  final ChatTrend kind;
  final String id, unit;
  final List<ChatSample> samples;
}

final class ChatFact {
  const ChatFact(this.source, this.value, {this.label, this.days, this.hour});
  final ChatSource source;
  final ChatValue value;
  final String? label;
  final int? days, hour;

  String render(AppStrings strings, {String? subject}) {
    final weekday = hour == null ? null : int.tryParse(label ?? '');
    return [
      subject ?? source.id,
      if (weekday != null && weekday >= 1 && weekday <= 7)
        strings.coachForecastWeekdays[weekday - 1]
      else if (label != null && value.metric != ChatMetric.cost)
        strings.coachChatLabel(label!),
      if (days != null) strings.coachChatDays(days!),
      if (hour != null) strings.caHour(hour!),
      if (value.metric == ChatMetric.cost && label != null)
        strings.miMoney(value.value, label!)
      else
        strings.coachChatMetric(value.metric.name,
            value.value.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '')),
    ].join(' · ');
  }
}

final class AssistantChatMessage {
  AssistantChatMessage({
    required this.id,
    required this.date,
    required this.role,
    required this.status,
    this.text,
    this.query,
    this.summary,
    this.modelVersion,
    this.coverage,
    this.target,
    Iterable<ChatSource> references = const [],
    Iterable<ChatSeries> series = const [],
    Iterable<ChatFact> facts = const [],
    Iterable<ChatChoice> choices = const [],
    Iterable<AssistantText> findings = const [],
    Iterable<AssistantText> reviews = const [],
    Iterable<AssistantText> followUps = const [],
  }) : series = List.unmodifiable(series),
       references = List.unmodifiable(references),
       facts = List.unmodifiable(facts),
       choices = List.unmodifiable(choices),
       findings = List.unmodifiable(findings),
       reviews = List.unmodifiable(reviews),
       followUps = List.unmodifiable(followUps);

  final String id;
  final DateTime date;
  final ChatRole role;
  final ChatStatus status;
  final String? text;
  final ChatQuery? query;
  final AssistantText? summary;
  final String? modelVersion;
  final AssistantCoverage? coverage;
  final CoachNavigationTab? target;
  final List<ChatFact> facts;
  final List<ChatSeries> series;
  final List<ChatSource> references;
  final List<ChatChoice> choices;
  final List<AssistantText> findings, reviews, followUps;
  Set<ChatSource> get sources => Set.unmodifiable({...references,
    for (final f in facts) f.source,
  });

  String render(AppStrings strings) {
    if (role == ChatRole.user) return text ?? '';
    final title = summary;
    return [
      if (title != null) strings.coachChat(title.code, title.parameters),
      for (final f in facts) f.render(strings),
      for (final item in findings)
        if (item.code.startsWith('chat.'))
          strings.coachChat(item.code, item.parameters),
      if (coverage == AssistantCoverage.partial) strings.coachChatPartial,
      for (final c in choices) '${c.label} (${c.id})',
    ].join('\n');
  }
}

final class AssistantChatSession {
  AssistantChatSession(this.id, this.scope, Iterable<AssistantChatMessage> history)
      : _history = List.unmodifiable(history);

  final String id;
  final CoachAssistantScope scope;
  final List<AssistantChatMessage> _history;
  List<AssistantChatMessage> get messages => scope.active ? _history : const [];
}
