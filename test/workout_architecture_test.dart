import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/program/model/exercise.dart';
import 'package:gymtactx/features/workout/controller/workout_controller.dart';
import 'package:gymtactx/features/workout/data/workout_history_store.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/model/workout_session_factory.dart';

const press = Exercise(
  name: 'Bench Press',
  category: ExerciseCategory.strength,
  setCount: 2,
  repetitionCount: 8,
);

void main() {
  test('set factory creates independent sets with the original defaults', () {
    final exercise = WorkoutSessionFactory.exercise(press, weight: 40);
    expect(exercise.sets.length, 2);
    exercise.sets.first.weight = 41;
    expect(exercise.sets.last.weight, 40);
    expect(WorkoutSessionFactory.recommendedSet(exercise).repetitions, 8);
  });

  test(
    'completed history is detached and read-only at every mutable level',
    () {
      final session = WorkoutSessionFactory.free('Session', [press])
        ..status = WorkoutSessionStatus.completed
        ..note = 'original';
      final active = session.exercises.first;
      active.sets.first.weight = 42;
      active.sets.first.isCompleted = true;
      final store = WorkoutHistoryStore();
      final saved = store.saveCompleted(session);

      active.sets.first.weight = 10;
      session.note = 'edited';
      expect(saved.note, 'original');
      expect(saved.exercises.first.sets.first.weight, 42);
      expect(saved.totalVolume, 336);
      expect(() => store.sessions.clear(), throwsUnsupportedError);
      expect(() => saved.exercises.clear(), throwsUnsupportedError);
      expect(() => saved.exercises.first.sets.clear(), throwsUnsupportedError);
      expect(
        () => saved.exercises.first.sets.first.weight = 1,
        throwsUnsupportedError,
      );
      expect(
        () => saved.exercises.first.restSeconds = 1,
        throwsUnsupportedError,
      );
      expect(() => saved.note = 'changed', throwsUnsupportedError);
    },
  );

  testWidgets('clock updates stay separate and undo still notifies', (
    tester,
  ) async {
    final controller = WorkoutController(
      session: WorkoutSessionFactory.free('Session', [press]),
    );
    var changes = 0;
    var clockChanges = 0;
    controller.addListener(() => changes++);
    controller.time.addListener(() => clockChanges++);
    controller.startWorkout();
    expect(changes, 1);
    await tester.pump(const Duration(seconds: 1));
    expect(changes, 1);
    expect(clockChanges, greaterThan(0));
    expect(controller.toggleSetCompletion(0), isTrue);
    expect(controller.time.value.remainingRestSeconds, 90);
    expect(changes, 2);
    expect(controller.toggleSetCompletion(0), isTrue);
    expect(changes, 3);
    expect(controller.time.value.remainingRestSeconds, 0);
    controller.skipRest();
    expect(changes, 3);
    controller.pauseWorkout();
    final stopped = controller.time.value;
    await tester.pump(const Duration(seconds: 1));
    expect(controller.time.value, stopped);
    controller.resumeWorkout();
    controller.dispose();
    await tester.pump(const Duration(seconds: 1));
  });
}
