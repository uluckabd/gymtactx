import '../../program/model/exercise.dart';

class PersonalRecord {
  const PersonalRecord({
    required this.exercise,
    required this.recordDate,
    required this.currentWeight,
    required this.repetitions,
    this.previousWeight,
  });

  final Exercise exercise;
  final DateTime recordDate;

  final double currentWeight;
  final double? previousWeight;
  final int repetitions;

  double? get improvement {
    final previous = previousWeight;

    if (previous == null) {
      return null;
    }

    return currentWeight - previous;
  }

  double? get improvementPercentage {
    final previous = previousWeight;

    if (previous == null || previous <= 0) {
      return null;
    }

    return ((currentWeight - previous) / previous) * 100;
  }
}
