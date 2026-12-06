import '../model/workout_session.dart';

class WorkoutHistoryStore {
  List<WorkoutSession> _sessions = const [];

  List<WorkoutSession> get sessions => _sessions;

  WorkoutSession saveCompleted(WorkoutSession session) {
    if (session.status != WorkoutSessionStatus.completed) {
      throw StateError('Only completed workouts belong in history.');
    }
    final snapshot = WorkoutSession.snapshot(session);
    _sessions = List.unmodifiable([snapshot, ..._sessions]);
    return snapshot;
  }
}
