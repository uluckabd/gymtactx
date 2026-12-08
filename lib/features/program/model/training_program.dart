import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/program/model/training_day.dart';
import 'package:gymtactx/features/program_requests/model/program_request_goal.dart';

class TrainingProgram {
  const TrainingProgram({
    required this.name,
    required this.trainerName,
    required this.durationWeeks,
    required this.exercises,
    this.id,
    this.gymId,
    this.memberId,
    this.coachId,
    this.trainingDays = const [],
    this.goal,
  });

  final String? id;
  final String? gymId;
  final String? memberId;
  final String? coachId;

  final String name;
  final String trainerName;
  final int durationWeeks;
  final ProgramRequestGoal? goal;

  final List<Exercise> exercises;
  final List<TrainingDay> trainingDays;

  bool get hasTrainingDays => trainingDays.isNotEmpty;

  int get trainingDayCount => trainingDays.length;

  List<Exercise> get allExercises {
    if (!hasTrainingDays) return exercises;

    return List.unmodifiable(trainingDays.expand((day) => day.exercises));
  }

  int get totalExerciseCount => allExercises.length;

  List<Exercise> getExercisesByCategory(ExerciseCategory category) {
    return allExercises
        .where((exercise) => exercise.category == category)
        .toList();
  }

  List<Exercise> getExercisesByMuscleGroup(MuscleGroup muscleGroup) {
    return allExercises
        .where(
          (exercise) =>
              exercise.category == ExerciseCategory.strength &&
              exercise.muscleGroup == muscleGroup,
        )
        .toList();
  }
}
