class AthleteStrengthPoint {
  const AthleteStrengthPoint({
    required this.sessionId,
    required this.exerciseId,
    required this.recordedAt,
    required this.estimatedOneRepMaxKg,
  });

  final String sessionId;
  final String exerciseId;
  final DateTime recordedAt;
  final double estimatedOneRepMaxKg;
}
