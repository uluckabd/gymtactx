import 'dart:async';
import 'package:flutter/foundation.dart';

import 'package:gymtactx/product/state/save_operation.dart';
import '../model/workout_session.dart';

class WorkoutHistoryStore extends ChangeNotifier {
  WorkoutHistoryStore({FutureOr<void> Function(WorkoutSession)? persist})
    : _persist = persist;

  final FutureOr<void> Function(WorkoutSession)? _persist;
  final _save = SaveOperation<WorkoutSession>();

  Future<SaveResult> saveCompletedAsync(
    WorkoutSession session, {
    required bool Function() isCurrent,
  }) {
    final snapshot = _completedSnapshot(session);
    return _save.run(
      snapshot,
      persist: _persist,
      isCurrent: isCurrent,
      commit: _add,
    );
  }

  List<WorkoutSession> _sessions = const [];

  List<WorkoutSession> get sessions => _sessions;

  WorkoutSession saveCompleted(WorkoutSession session) {
    final snapshot = _completedSnapshot(session);
    _add(snapshot);
    return snapshot;
  }

  WorkoutSession _completedSnapshot(WorkoutSession session) {
    if (session.status != WorkoutSessionStatus.completed) {
      throw StateError('Only completed workouts belong in history.');
    }
    return WorkoutSession.snapshot(session);
  }

  void _add(WorkoutSession snapshot) {
    _sessions = List.unmodifiable([snapshot, ..._sessions]);
    notifyListeners();
  }
}
