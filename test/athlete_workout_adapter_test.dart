import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/data/athlete_workout_adapter.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/workout/model/workout_exercise.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/model/workout_set.dart';

void main() {
  const adapter = AthleteWorkoutAdapter();

  WorkoutSession createSession({
    WorkoutSessionStatus status = WorkoutSessionStatus.completed,
    double distance = 0,
  }) {
    return WorkoutSession(
      id: 'session_1',
      title: 'Test Workout',
      type: WorkoutSessionType.planned,
      status: status,
      exercises: [
        WorkoutExercise(
          exercise: Exercise(
            id: 'bench_press',
            name: 'Bench Press',
            category: ExerciseCategory.strength,
            muscleGroup: MuscleGroup.chest,
          ),
          recommendedSetCount: 2,
          recommendedDistanceKm: distance,
          recommendedRepetitions: 8,
          recommendedWeight: 80,
          sets: [
            WorkoutSet(weight: 80, repetitions: 8, isCompleted: true),
            WorkoutSet(weight: 90, repetitions: 8, isCompleted: false),
          ],
        ),
      ],
    )..finishedAt = DateTime(2026, 12, 13);
  }

  test('Reject reversed dates, incompatible units and overflowing volume', () {
    final reversed = createSession();
    reversed.startedAt = reversed.finishedAt!.add(const Duration(seconds: 1));
    final overflow = createSession();
    overflow.exercises.single.sets.first.weight = double.maxFinite;
    for (final invalid in [
      reversed,
      overflow,
      createSession(distance: 1),
      createSession(distance: double.nan),
    ]) {
      expect(adapter.convert([invalid]), isEmpty);
      expect(
        adapter.convert([invalid, createSession()]).length,
        lessThanOrEqualTo(1),
      );
    }
    expect(adapter.convert([reversed, createSession()]), hasLength(1));
  });

  test('Tamamlanan set doğru dönüştürülür', () {
    final samples = adapter.convert([createSession()]);

    expect(samples.length, 1);
    expect(samples.first.sessionId, 'session_1');
    expect(samples.first.exerciseId, 'bench_press');
    expect(samples.first.weightKg, 80);
    expect(samples.first.repetitions, 8);
    expect(samples.first.volumeKg, 640);
  });

  test('İptal edilen antrenman dahil edilmez', () {
    final samples = adapter.convert([
      createSession(status: WorkoutSessionStatus.cancelled),
    ]);

    expect(samples, isEmpty);
  });

  test('Devam eden antrenman dahil edilmez', () {
    final samples = adapter.convert([
      createSession(status: WorkoutSessionStatus.active),
    ]);

    expect(samples, isEmpty);
  });

  test('Aynı antrenman iki kez hesaplanmaz', () {
    final session = createSession();

    final samples = adapter.convert([
      session,
      WorkoutSession.snapshot(session),
    ]);

    expect(samples.length, 1);
  });

  test('Bitiş tarihi olmayan antrenman dahil edilmez', () {
    final session = createSession()..finishedAt = null;

    expect(adapter.convert([session]), isEmpty);
  });
}
