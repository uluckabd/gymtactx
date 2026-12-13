class AthleteSetSample {
  const AthleteSetSample({
    required this.sessionId,
    required this.exerciseId,
    required this.performedAt,
    required this.weightKg,
    required this.repetitions,
  });

  final String sessionId;
  final String exerciseId;
  final DateTime performedAt;
  final double weightKg;
  final int repetitions;

  bool get isValid =>
      sessionId.trim().isNotEmpty &&
      exerciseId.trim().isNotEmpty &&
      weightKg.isFinite &&
      weightKg >= 0 &&
      repetitions > 0 &&
      (weightKg * repetitions).isFinite;

  double get volumeKg => isValid ? weightKg * repetitions : 0;
}
