import 'dart:async';

import '../../coach/main/model/coach_navigation_tab.dart';
import '../data/assistant_provider.dart';
import '../model/assistant_chat.dart';
import '../model/coach_assistant_context.dart';
import '../model/coach_assistant_response.dart';
import 'assistant_query_analysis.dart';
import 'assistant_query_router.dart';
import 'coach_assistant_service.dart';

final class AssistantChatService {
  AssistantChatService(this._service, this._provider)
      : _router = AssistantQueryRouter(
            _service.scope, _service.athletes, _service.machines),
        _id = 'chat-${_service.scope.generation}-${_next++}' {
    _service.scope.check();
    _service.scope.watchSession(close);
  }

  static int _next = 0;
  final String _id;
  final CoachAssistantService _service;
  final AssistantProvider _provider;
  final AssistantQueryRouter _router;
  final _messages = <AssistantChatMessage>[];
  Future<void> _queue = Future.value();
  ChatQuery? _context;
  ChatRoute? _pending;
  String? _pendingText;
  int _sequence = 0;
  bool _closed = false;
  Completer<void>? _cancel;
  AssistantChatSession? _snapshot;

  AssistantChatSession get session =>
      _snapshot ??= AssistantChatSession(_id, _service.scope, _messages);

  void close() {
    if (_closed) return;
    _closed = true;
    _cancel?.complete();
    _service.scope.unwatchSession(close);
    _messages.clear();
    _snapshot = null;
    _context = null;
    _pending = null;
    _pendingText = null;
  }

  bool get _active => !_closed && _service.scope.active;

  Future<AssistantChatMessage> send(String input) {
    final result = _queue.then((_) => _reply(input.trim()));
    _queue = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  Future<AssistantChatMessage> _reply(String input) async {
    ChatQuery? query;
    AssistantChatMessage error(ChatStatus status, [List<ChatChoice> choices = const []]) {
      if (!_active) status = ChatStatus.invalidSession;
      final message = AssistantChatMessage(
        id: '$_id-${_sequence++}', date: DateTime.now(),
        role: ChatRole.assistant, status: status,
        query: _active ? query : null, choices: _active ? choices : const [],
        summary: AssistantText('chat.${status.name}'),
        coverage: switch (status) {
          ChatStatus.insufficient => AssistantCoverage.missing,
          ChatStatus.failed => AssistantCoverage.failed,
          _ => AssistantCoverage.unavailable,
        },
      );
      if (_active) {
        _context = null;
        _messages.add(message);
        _snapshot = null;
      }
      return message;
    }

    if (!_active) return error(ChatStatus.invalidSession);
    _snapshot = null;
    final now = DateTime.now();
    if (_messages.length >= 99) _messages.removeRange(0, 2);
    if (input.isEmpty || input.length > 1000) return error(ChatStatus.clarify);
    _messages.add(AssistantChatMessage(
      id: '$_id-${_sequence++}', date: now, role: ChatRole.user,
      status: ChatStatus.sent, text: input,
    ));
    try {
      final pending = _pending;
      _pending = null;
      final choice = pending?.choices.where((c) => c.id == input).firstOrNull;
      final original = _pendingText;
      _pendingText = null;
      final route = _router.route(choice == null ? input : original!, now,
          _context, selected: choice?.id);
      query = route.query;
      if (route.issue case final issue?) {
        if (issue == ChatStatus.clarify && route.query.intent != ChatIntent.comparison) {
          _pending = route;
          _pendingText = input;
        }
        return error(issue, route.choices);
      }
      final analysis = AssistantQueryAnalysis(_service, query);
      final cancel = _cancel = Completer<void>();
      await Future.any<void>([analysis.load(), cancel.future])
          .timeout(const Duration(seconds: 45));
      if (!_active) return error(ChatStatus.invalidSession);
      final request = analysis.summary(cancel.future);
      final explanation = await Future.any<AssistantExplanation?>([
        _provider.explain(request), cancel.future.then((_) => null),
      ]).timeout(const Duration(seconds: 15));
      if (!_active) return error(ChatStatus.invalidSession);
      if (explanation == null || explanation.intent != query.intent ||
          !RegExp(r'^[a-zA-Z0-9_.-]{1,64}$').hasMatch(explanation.modelVersion)) {
        return error(ChatStatus.failed);
      }
      final summary = AssistantText('chat.${explanation.intent.name}');
      _cancel = null;
      final category = query.intent.category;
      final message = AssistantChatMessage(
        id: '$_id-${_sequence++}', date: DateTime.now(),
        role: ChatRole.assistant, status: ChatStatus.answered,
        summary: summary, query: query, facts: analysis.facts,
        modelVersion: explanation.modelVersion,
        references: analysis.references,
        series: analysis.series,
        findings: analysis.findings, reviews: analysis.reviews,
        coverage: analysis.coverage,
        target: switch (category) {
          AssistantCategory.athlete => CoachNavigationTab.members,
          AssistantCategory.machine => CoachNavigationTab.gym,
          AssistantCategory.gym => CoachNavigationTab.home,
        },
        followUps: [
          if (query.machine != null) AssistantText('chat.askRisk'),
          if (query.member != null) AssistantText('chat.askAttendance'),
          AssistantText('chat.askBriefing'),
        ],
      );
      _context = query;
      _messages.add(message);
      _snapshot = null;
      return message;
    } on ChatStatus catch (status) {
      return error(status);
    } catch (_) {
      return error(ChatStatus.failed);
    } finally {
      final cancel = _cancel;
      if (cancel != null && !cancel.isCompleted) cancel.complete();
      _cancel = null;
    }
  }
}
