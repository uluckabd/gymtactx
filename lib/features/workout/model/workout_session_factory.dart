import '../../program/model/exercise.dart';
import 'workout_exercise.dart';
import 'workout_session.dart';
import 'workout_set.dart';

abstract final class WorkoutSessionFactory {
  static WorkoutSession free(String title, Iterable<Exercise> exercises) =>
      WorkoutSession(
        title: title,
        type: WorkoutSessionType.free,
        exercises: exercises.map((item) => exercise(item)).toList(),
      );

  static WorkoutExercise exercise(Exercise definition, {double weight = 0}) {
    final count = definition.setCount ?? 1;
    final repetitions = definition.repetitionCount ?? 0;
    final duration = definition.duration ?? 0;
    final durationSeconds =
        definition.durationUnit == ExerciseDurationUnit.minute
        ? duration * 60
        : duration;
    final workout = WorkoutExercise(
      exercise: definition,
      recommendedSetCount: count,
      recommendedRepetitions: repetitions,
      recommendedWeight: weight,
      recommendedDurationSeconds: durationSeconds,
      sets: [],
    );
    workout.sets.addAll(List.generate(count, (_) => recommendedSet(workout)));
    return workout;
  }

  static WorkoutSet recommendedSet(WorkoutExercise exercise) => WorkoutSet(
    weight: exercise.recommendedWeight,
    repetitions: exercise.recommendedRepetitions,
    durationSeconds: exercise.recommendedDurationSeconds,
    distanceKm: exercise.recommendedDistanceKm,
  );
}
