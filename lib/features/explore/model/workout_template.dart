import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import 'exercise_detail.dart';

enum WorkoutGoal { muscleGain, fatLoss, strengthGain, generalFitness }

extension WorkoutGoalExtension on WorkoutGoal {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case WorkoutGoal.muscleGain:
        return strings.muscleGain;

      case WorkoutGoal.fatLoss:
        return strings.fatLoss;

      case WorkoutGoal.strengthGain:
        return strings.strengthGain;

      case WorkoutGoal.generalFitness:
        return strings.generalFitness;
    }
  }
}

class WorkoutTemplate {
  const WorkoutTemplate({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.goal,
    required this.durationWeeks,
    required this.workoutDays,
    this.imagePath,
    this.isPopular = false,
  });

  final String id;
  final String title;
  final String description;

  final ExerciseDifficulty difficulty;
  final WorkoutGoal goal;

  final int durationWeeks;

  final List<TemplateWorkoutDay> workoutDays;

  final String? imagePath;
  final bool isPopular;

  int get daysPerWeek => workoutDays.length;

  int get exerciseCount =>
      workoutDays.fold<int>(0, (total, day) => total + day.exercises.length);
}

class TemplateWorkoutDay {
  const TemplateWorkoutDay({
    required this.dayNumber,
    required this.title,
    required this.exercises,
  });

  final int dayNumber;
  final String title;

  final List<TemplateExercise> exercises;
}

class TemplateExercise {
  const TemplateExercise({
    required this.exercise,
    required this.setCount,
    required this.repetitions,
    this.restSeconds = 90,
  });

  final Exercise exercise;

  final int setCount;
  final int repetitions;
  final int restSeconds;
}
