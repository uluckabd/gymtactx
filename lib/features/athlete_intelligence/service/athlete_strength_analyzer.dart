import 'package:gymtactx/features/athlete_intelligence/model/athlete_set_sample.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_strength_point.dart';

class AthleteStrengthAnalyzer {
  const AthleteStrengthAnalyzer();

  // Tahmini maksimum kuvvet hesabı.

  double? estimateOneRepMax(AthleteSetSample sample) {
    if (!sample.isValid || sample.weightKg <= 0 || sample.repetitions > 10) {
      return null;
    }

    if (sample.repetitions == 1) {
      return sample.weightKg;
    }

    final estimate = sample.weightKg * (1 + sample.repetitions / 30);

    return estimate.isFinite ? estimate : null;
  }

  // Her antrenmandaki en yüksek kuvvet tahminini bul.

  List<AthleteStrengthPoint> analyzeExercise({
    required String exerciseId,
    required Iterable<AthleteSetSample> samples,
  }) {
    final bestBySession = <String, AthleteStrengthPoint>{};

    for (final sample in samples) {
      if (sample.exerciseId != exerciseId) {
        continue;
      }

      final estimate = estimateOneRepMax(sample);

      if (estimate == null) continue;

      final previous = bestBySession[sample.sessionId];

      if (previous != null && previous.estimatedOneRepMaxKg >= estimate) {
        continue;
      }

      bestBySession[sample.sessionId] = AthleteStrengthPoint(
        sessionId: sample.sessionId,
        exerciseId: sample.exerciseId,
        recordedAt: sample.performedAt,
        estimatedOneRepMaxKg: estimate,
      );
    }

    final points = bestBySession.values.toList()
      ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));

    return List.unmodifiable(points);
  }
}
