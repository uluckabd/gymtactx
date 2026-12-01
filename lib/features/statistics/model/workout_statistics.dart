class WorkoutStatistics {
  const WorkoutStatistics({
    required this.workoutCount,
    required this.totalDuration,
    required this.totalVolume,
    required this.completedSetCount,
    required this.totalRepetitions,
    this.previousPeriodVolume = 0,
  });

  final int workoutCount;
  final Duration totalDuration;
  final double totalVolume;
  final int completedSetCount;
  final int totalRepetitions;
  final double previousPeriodVolume;

  Duration get averageWorkoutDuration {
    if (workoutCount == 0) {
      return Duration.zero;
    }

    return Duration(seconds: (totalDuration.inSeconds / workoutCount).round());
  }

  double? get volumeChangePercentage {
    if (previousPeriodVolume <= 0) {
      return null;
    }

    return ((totalVolume - previousPeriodVolume) / previousPeriodVolume) * 100;
  }

  bool get hasWorkouts => workoutCount > 0;
}
