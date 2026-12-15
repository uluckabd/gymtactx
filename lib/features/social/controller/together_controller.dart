import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../auth/session/app_session.dart';
import '../data/story_sources.dart';
import '../model/gym_together.dart';
import '../service/together_calendar.dart';
import '../service/together_service.dart';

class TogetherController extends ChangeNotifier implements TeamStorySource {
  TogetherController(this.service) {
    service.session.addListener(_clear);
    _subscription = service.changes.listen((_) {
      if (!_active) return;
      if (_window != null && !_writing) {
        unawaited(refresh());
      } else {
        notifyListeners();
      }
    }, onError: (Object error) {
      if (!_active) return;
      _revision++;
      _events = const [];
      _error = error;
      _loading = false;
      notifyListeners();
    });
  }

  final TogetherService service;

  @override
  AppSession get teamSession => service.session;

  @override
  CompletedSocialResult? completedTeamWorkout(String id) =>
      _active ? service.completedTeamWorkout(id) : null;

  late final StreamSubscription<void> _subscription;
  (DateTime, DateTime)? _window;
  int _revision = 0;
  bool _disposed = false, _loading = false, _writing = false;
  Object? _error;
  List<TogetherEvent> _events = const [];
  Set<PlanWarning> _warnings = const {};

  bool get _active => !_disposed && service.current;
  bool get loading => _loading || _writing;
  Object? get error => _error;
  List<TogetherEvent> get events => _events;
  Set<PlanWarning> get warnings => _warnings;
  Iterable<TogetherSlot> get calendar =>
      service.calendar.slots(_events, service.user);
  Iterable<TogetherEvent> get invitations => _events.where((e) =>
      e.status == TogetherStatus.planned && e.plan.start.isAfter(DateTime.now()) &&
      e.participants[service.user] == Attendance.pending);

  Future<void> load(DateTime from, DateTime until) {
    _window = (from, until);
    return refresh();
  }

  Future<void> refresh() async {
    final range = _window;
    if (!_active || range == null) return;
    final revision = ++_revision;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final list = await service.between(range.$1, range.$2);
      if (_active && revision == _revision) _events = list;
    } catch (error) {
      if (!_active || revision != _revision) return;
      _events = const [];
      _error = error;
    } finally {
      if (_active && revision == _revision) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  Future<TogetherEvent?> create(TogetherPlan plan, {Set<String> guests = const {}}) =>
      _write(() => service.create(plan, guests: guests));

  Future<TogetherEvent?> apply(TogetherEvent event, TogetherAction action) =>
      _write(() => service.apply(event, action));

  Future<TogetherEvent?> _write(Future<PlanReview> Function() operation) async {
    if (!_active || _writing) return null;
    _writing = true;
    _error = null;
    _warnings = const {};
    notifyListeners();
    try {
      final result = await operation();
      if (!_active) return null;
      _warnings = result.warnings;
      await refresh();
      return _active ? result.event : null;
    } catch (error) {
      if (_active) _error = error;
      return null;
    } finally {
      if (_active) {
        _writing = false;
        notifyListeners();
      }
    }
  }

  void _clear() {
    _revision++;
    _loading = _writing = false;
    _window = null;
    _events = const [];
    _error = null;
    _warnings = const {};
    unawaited(_subscription.cancel());
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    service.session.removeListener(_clear);
    _clear();
    super.dispose();
  }
}
