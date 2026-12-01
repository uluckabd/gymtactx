import '../../program/model/exercise.dart';

class ExercisePerformance {
  const ExercisePerformance({
    required this.exercise,
    required this.date,
    required this.maximumWeight,
    required this.totalVolume,
    required this.totalRepetitions,
    required this.completedSetCount,
    required this.bestSetWeight,
    required this.bestSetRepetitions,
  });

  final Exercise exercise;
  final DateTime date;

  final double maximumWeight;
  final double totalVolume;

  final int totalRepetitions;
  final int completedSetCount;

  final double bestSetWeight;
  final int bestSetRepetitions;

  double? get estimatedOneRepMax {
    if (bestSetWeight <= 0 ||
        bestSetRepetitions <= 0 ||
        bestSetRepetitions > 10) {
      return null;
    }

    if (bestSetRepetitions == 1) {
      return bestSetWeight;
    }

    return bestSetWeight * (1 + bestSetRepetitions / 30);
  }
}
