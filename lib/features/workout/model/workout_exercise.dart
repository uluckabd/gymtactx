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
    int restSeconds = 90,
  }) : _isSnapshot = false,
       _restSeconds = restSeconds;

  WorkoutExercise.snapshot(WorkoutExercise source)
    : _isSnapshot = true,
      exercise = source.exercise,
      recommendedSetCount = source.recommendedSetCount,
      recommendedRepetitions = source.recommendedRepetitions,
      recommendedWeight = source.recommendedWeight,
      recommendedDurationSeconds = source.recommendedDurationSeconds,
      recommendedDistanceKm = source.recommendedDistanceKm,
      sets = List.unmodifiable(source.sets.map(WorkoutSet.snapshot)),
      _restSeconds = source.restSeconds;

  final bool _isSnapshot;

  int _restSeconds;
  int get restSeconds => _restSeconds;
  set restSeconds(int value) {
    if (_isSnapshot) throw UnsupportedError('Workout history is read-only.');
    _restSeconds = value;
  }

  final Exercise exercise;

  final int recommendedSetCount;
  final int recommendedRepetitions;
  final double recommendedWeight;
  final int recommendedDurationSeconds;
  final double recommendedDistanceKm;

  final List<WorkoutSet> sets;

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
