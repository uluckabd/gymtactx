import '../../program/model/exercise.dart';

class MuscleStatistics {
  const MuscleStatistics({
    required this.muscleGroup,
    required this.completedSetCount,
    required this.totalVolume,
  });

  final MuscleGroup muscleGroup;

  final int completedSetCount;
  final double totalVolume;

  double getPercentage(int totalSets) {
    if (totalSets <= 0) {
      return 0;
    }

    return (completedSetCount / totalSets) * 100;
  }
}
