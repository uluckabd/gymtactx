import 'dart:async';
import 'package:flutter/widgets.dart';
import '../../auth/session/app_session.dart';
import '../../coach/dashboard/data/coach_dashboard_repository.dart';
import '../../coach/dashboard/data/mock_coach_dashboard_repository.dart';
import '../../machine_intelligence/controller/machine_controller.dart';
import '../data/coach_assistant_adapters.dart';
import '../data/assistant_provider.dart';
import '../model/assistant_chat.dart';
import '../model/coach_daily_briefing.dart';
import '../model/coach_recommendation.dart';
import '../service/assistant_chat_service.dart';
import '../service/coach_assistant_service.dart';

typedef BriefingState = ({CoachDailyBriefing? data, bool loading, bool failed});
typedef ConversationState = ({
  List<AssistantChatMessage> messages, String? pending, String? retry,
});

final class CoachAssistantController with WidgetsBindingObserver {
  CoachAssistantController._(this.service, this.machines, this._provider) {
    service.scope.watchSession(close);
    WidgetsBinding.instance.addObserver(this);
    machines.addListener(_changed);
    refresh();
  }

  static CoachAssistantController? create(String gym, String coach,
      CoachDashboardRepository dashboard, MachineController? machines,
      {AssistantProvider provider = const RuleBasedAssistantProvider()}) {
    if (dashboard is! MockCoachDashboardRepository || machines == null ||
        !machines.active || machines.store.gymId != gym ||
        machines.faults.coachId != coach ||
        machines.store.isDemo != (AppSession.shared.kind == SessionKind.demo)) {
      return null;
    }
    try {
      final service = CoachAssistantService.local(
        gymId: gym, coachId: coach, dashboard: dashboard, intelligence: machines,
      );
      return CoachAssistantController._(service, machines, provider);
    } on StateError {
      return null;
    }
  }

  final CoachAssistantService service;
  final AssistantProvider _provider;
  final MachineController machines;
  final live = ValueNotifier(true);
  final briefing = ValueNotifier<BriefingState>(
      (data: null, loading: true, failed: false));
  final category = ValueNotifier<RecommendationCategory?>(null);
  final conversation = ValueNotifier<ConversationState>(
      (messages: const [], pending: null, retry: null));
  AssistantChatService? _chat;
  Future<void>? _loading;
  bool _dirty = false;
  bool _disposed = false;
  Object? _lastSummary;
  bool get active => !_disposed && live.value && service.scope.active && machines.active;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !active) return;
    final previous = briefing.value.data?.reference;
    final now = DateTime.now();
    if (previous == null || previous.day != now.day ||
        now.difference(previous) >= const Duration(minutes: 5)) {
      refresh();
    }
  }

  DemoAssistantAthletes? get athletes {
    final source = service.athletes;
    return active && source is DemoAssistantAthletes && source.repository.active
        ? source : null;
  }

  String? memberName(String id) => athletes?.repository.members
      .where((m) => m.id == id).firstOrNull?.fullName;

  String? machineName(String id) =>
      active ? machines.store.inventory.getMachine(id)?.name : null;

  void _changed() {
    if (!active) {
      close();
    } else if (machines.summary != null || machines.failed) {
      if (!machines.failed && identical(_lastSummary, machines.summary)) return;
      final hadSummary = _lastSummary != null;
      _lastSummary = machines.summary;
      if (_loading != null) {
        _dirty = _dirty || hadSummary || briefing.value.data != null;
      } else {
        refresh();
      }
    }
  }

  Future<void> refresh() => _loading ??= _refresh().whenComplete(() {
    _loading = null;
    if (_dirty && active) {
      _dirty = false;
      refresh();
    }
  });

  Future<void> _refresh() async {
    if (!active) return;
    final old = briefing.value.data;
    briefing.value = (data: old, loading: true, failed: false);
    try {
      final data = await service.briefing.today();
      if (active) briefing.value = (data: data, loading: false, failed: false);
    } catch (_) {
      if (active) briefing.value = (data: old, loading: false, failed: true);
    }
  }

  Future<void> send(String input) async {
    final text = input.trim();
    if (!active || text.isEmpty || conversation.value.pending != null) return;
    final chat = _chat ??= service.openChat(provider: _provider);
    conversation.value = (messages: chat.session.messages, pending: text, retry: null);
    try {
      final reply = await chat.send(text);
      if (!active || !identical(chat, _chat)) return;
      conversation.value = (
        messages: chat.session.messages, pending: null,
        retry: reply.status == ChatStatus.failed ? text : null,
      );
    } catch (_) {
      if (active && identical(chat, _chat)) {
        conversation.value = (messages: chat.session.messages, pending: null, retry: text);
      }
    }
  }

  void resetChat() {
    final old = _chat;
    _chat = null;
    if (old != null) service.releaseChat(old);
    conversation.value = (messages: const [], pending: null, retry: null);
  }

  void close() {
    if (!live.value) return;
    WidgetsBinding.instance.removeObserver(this);
    service.scope.unwatchSession(close);
    machines.removeListener(_changed);
    _chat = null;
    service.dispose();
    live.value = false;
    briefing.value = (data: null, loading: false, failed: false);
    conversation.value = (messages: const [], pending: null, retry: null);
  }

  void dispose() {
    _disposed = true;
    scheduleMicrotask(() {
      close();
      live.dispose();
      briefing.dispose();
      category.dispose();
      conversation.dispose();
    });
  }
}
