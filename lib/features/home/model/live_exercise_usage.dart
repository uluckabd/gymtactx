import '../../program/model/exercise.dart';

class LiveExerciseUsage {
  const LiveExerciseUsage({
    required this.exerciseId,
    required this.exercise,
    required this.activePeople,
    required this.updatedAt,
    this.isEstimated = false,
    this.imagePath,
  });

  final String exerciseId;

  final Exercise exercise;

  final int activePeople;

  final DateTime updatedAt;

  final bool isEstimated;

  final String? imagePath;

  String get exerciseName => exercise.name;

  double usageRatio(int totalPeople) {
    if (totalPeople <= 0) return 0;

    return activePeople / totalPeople;
  }

  double progressValue(int totalPeople) {
    return usageRatio(totalPeople).clamp(0.0, 1.0).toDouble();
  }

  int usagePercentage(int totalPeople) {
    return (usageRatio(totalPeople) * 100).round();
  }
}
