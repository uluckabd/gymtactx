import 'package:gymtactx/features/athlete_intelligence/model/athlete_set_sample.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/workout/model/workout_exercise.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';

class AthleteWorkoutAdapter {
  const AthleteWorkoutAdapter();

  static bool usesRepetitions(WorkoutExercise item) =>
      item.exercise.category != ExerciseCategory.cardio &&
      (item.exercise.duration ?? 0) == 0 &&
      item.recommendedDurationSeconds == 0 &&
      item.recommendedDistanceKm == 0;

  List<AthleteSetSample> convert(Iterable<WorkoutSession> sessions) {
    final samples = <AthleteSetSample>[];
    final processedSessions = <String>{};

    for (final session in sessions) {
      if (session.status != WorkoutSessionStatus.completed) {
        continue;
      }

      final finishedAt = session.finishedAt;

      if (finishedAt == null || session.startedAt?.isAfter(finishedAt) == true) {
        continue;
      }

      if (session.id.trim().isEmpty || !processedSessions.add(session.id)) {
        continue;
      }

      for (final workoutExercise in session.exercises) {
        if (!usesRepetitions(workoutExercise)) continue;

        final exerciseId = workoutExercise.exercise.id;

        for (final set in workoutExercise.sets) {
          if (!set.isCompleted ||
              set.durationSeconds != 0 ||
              set.distanceKm != 0) {
            continue;
          }

          final sample = AthleteSetSample(
            sessionId: session.id,
            exerciseId: exerciseId,
            performedAt: finishedAt,
            weightKg: set.weight,
            repetitions: set.repetitions,
          );

          if (sample.isValid) {
            samples.add(sample);
          }
        }
      }
    }

    samples.sort((a, b) => a.performedAt.compareTo(b.performedAt));

    return List.unmodifiable(samples);
  }
}
