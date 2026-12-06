class WorkoutPersonalRecord {
  const WorkoutPersonalRecord({
    required this.exerciseName,
    this.exerciseId,
    required this.previousWeight,
    required this.currentWeight,
    required this.repetitions,
    required this.recordDate,
  });

  final String exerciseName;
  final String? exerciseId;
  final double previousWeight;
  final double currentWeight;
  final int repetitions;
  final DateTime recordDate;

  double get improvement => currentWeight - previousWeight;

  double get improvementPercentage {
    if (previousWeight <= 0) {
      return 0;
    }

    return (improvement / previousWeight) * 100;
  }
}
