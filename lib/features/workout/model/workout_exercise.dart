import '../../program/model/exercise.dart';
import 'workout_set.dart';

class WorkoutExercise {
  WorkoutExercise({
    required this.exercise,
    required this.recommendedSetCount,
    required this.recommendedRepetitions,
    required this.recommendedWeight,
    required this.sets,
    this.recommendedDurationSeconds = 0,
    this.recommendedDistanceKm = 0,
    this.restSeconds = 90,
  });

  final Exercise exercise;

  final int recommendedSetCount;
  final int recommendedRepetitions;
  final double recommendedWeight;
  final int recommendedDurationSeconds;
  final double recommendedDistanceKm;

  final List<WorkoutSet> sets;

  int restSeconds;

  int get setCount => sets.length;

  int get completedSetCount {
    return sets.where((set) => set.isCompleted).length;
  }

  bool get isCompleted {
    return sets.isNotEmpty && sets.every((set) => set.isCompleted);
  }

  double get totalVolume {
    return sets.fold(0.0, (total, set) => total + set.volume);
  }
}
