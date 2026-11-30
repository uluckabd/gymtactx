import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';

enum WorkoutStatus { planned, completed, missed }

class ScheduledWorkout {
  const ScheduledWorkout({
    required this.date,
    required this.title,
    required this.category,
    required this.exercises,
    required this.estimatedMinutes,
    required this.status,
  });

  final DateTime date;
  final String title;
  final ExerciseCategory category;
  final List<Exercise> exercises;
  final int estimatedMinutes;
  final WorkoutStatus status;

  int get exerciseCount {
    return exercises.length;
  }

  int get totalSets {
    return exercises.fold<int>(
      0,
      (total, exercise) => total + (exercise.setCount ?? 0),
    );
  }
}

extension WorkoutStatusExtension on WorkoutStatus {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case WorkoutStatus.planned:
        return strings.plannedWorkout;

      case WorkoutStatus.completed:
        return strings.completedWorkout;

      case WorkoutStatus.missed:
        return strings.missedWorkout;
    }
  }
}
