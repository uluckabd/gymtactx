class WorkoutChartPoint {
  const WorkoutChartPoint({
    required this.label,
    required this.volume,
    required this.completedSets,
    required this.repetitions,
    required this.durationMinutes,
  });

  final String label;
  final double volume;
  final int completedSets;
  final int repetitions;
  final int durationMinutes;
}
