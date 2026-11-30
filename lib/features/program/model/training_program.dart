import 'exercise.dart';

class TrainingProgram {
  const TrainingProgram({
    required this.name,
    required this.trainerName,
    required this.durationWeeks,
    required this.exercises,
  });

  final String name;
  final String trainerName;
  final int durationWeeks;
  final List<Exercise> exercises;

  List<Exercise> getExercisesByCategory(ExerciseCategory category) {
    return exercises
        .where((exercise) => exercise.category == category)
        .toList();
  }

  List<Exercise> getExercisesByMuscleGroup(MuscleGroup muscleGroup) {
    return exercises
        .where(
          (exercise) =>
              exercise.category == ExerciseCategory.strength &&
              exercise.muscleGroup == muscleGroup,
        )
        .toList();
  }
}
