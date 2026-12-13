import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';

void main() {
  WorkoutSession createSession() {
    return WorkoutSession(
      title: 'Test Workout',
      type: WorkoutSessionType.planned,
      exercises: [],
    );
  }

  test('Her yeni antrenmanın kimliği farklıdır', () {
    final first = createSession();
    final second = createSession();

    expect(first.id, isNotEmpty);
    expect(first.id, isNot(second.id));
  });

  test('Snapshot antrenman kimliğini korur', () {
    final session = createSession();
    final snapshot = WorkoutSession.snapshot(session);

    expect(snapshot.id, session.id);
  });

  test('Dışarıdan verilen kimlik korunur', () {
    final session = WorkoutSession(
      id: 'backend_session_001',
      title: 'Test Workout',
      type: WorkoutSessionType.planned,
      exercises: [],
    );

    expect(session.id, 'backend_session_001');
  });
}
