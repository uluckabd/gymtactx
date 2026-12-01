import 'workout_exercise.dart';

enum WorkoutSessionType { planned, free }

enum WorkoutSessionStatus { notStarted, active, paused, completed, cancelled }

class WorkoutSession {
  WorkoutSession({
    required this.title,
    required this.type,
    required this.exercises,
    this.programName,
    this.trainerName,
    this.estimatedMinutes = 0,
    this.status = WorkoutSessionStatus.notStarted,
  });

  final String title;
  final WorkoutSessionType type;

  final String? programName;
  final String? trainerName;

  final int estimatedMinutes;

  final List<WorkoutExercise> exercises;

  WorkoutSessionStatus status;

  DateTime? startedAt;
  DateTime? finishedAt;

  Duration elapsedDuration = Duration.zero;

  String note = '';

  int get exerciseCount => exercises.length;

  int get totalSetCount {
    return exercises.fold(0, (total, exercise) => total + exercise.setCount);
  }

  int get completedSetCount {
    return exercises.fold(
      0,
      (total, exercise) => total + exercise.completedSetCount,
    );
  }

  int get completedExerciseCount {
    return exercises.where((exercise) => exercise.isCompleted).length;
  }

  int get performedExerciseCount {
    return exercises.where((exercise) => exercise.completedSetCount > 0).length;
  }

  double get totalVolume {
    return exercises.fold(
      0.0,
      (total, exercise) => total + exercise.totalVolume,
    );
  }

  double get progress {
    if (totalSetCount == 0) {
      return 0;
    }

    return completedSetCount / totalSetCount;
  }

  int get progressPercentage {
    return (progress * 100).round();
  }

  bool get isFreeWorkout {
    return type == WorkoutSessionType.free;
  }

  bool get isOngoing {
    return status == WorkoutSessionStatus.active ||
        status == WorkoutSessionStatus.paused;
  }
}
