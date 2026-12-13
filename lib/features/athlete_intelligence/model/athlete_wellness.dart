enum WellnessOrigin { member, wearable, backend }

enum FatigueLevel { insufficient, low, moderate, high }

enum FatigueTrend { insufficient, increasing, notIncreasing }

/// All ratings use a 0–10 scale. Unreported fields stay null.
final class AthleteWellness {
  AthleteWellness({
    required this.memberId,
    required DateTime recordedAt,
    this.sessionId,
    this.origin = WellnessOrigin.member,
    this.fatigue,
    this.rpe,
    this.sleep,
    this.sleepQuality,
    this.soreness,
    this.energy,
  }) : recordedAt = recordedAt.toUtc() {
    if (memberId.trim().isEmpty ||
        (sessionId != null && sessionId!.trim().isEmpty) ||
        [
          fatigue,
          rpe,
          sleepQuality,
          soreness,
          energy,
        ].nonNulls.any((v) => !v.isFinite || v < 0 || v > 10) ||
        (sleep != null &&
            (sleep!.isNegative || sleep! > const Duration(days: 1)))) {
      throw ArgumentError('Invalid wellness observation');
    }
  }
  final String memberId;
  final DateTime recordedAt;
  final String? sessionId;
  final WellnessOrigin origin;
  final double? fatigue, rpe, sleepQuality, soreness, energy;
  final Duration? sleep;
}

typedef WellnessEvidence = ({
  AthleteWellness? fatigue,
  AthleteWellness? sleep,
  AthleteWellness? sleepQuality,
  AthleteWellness? soreness,
  AthleteWellness? energy,
});

final class WellnessPolicy {
  WellnessPolicy({
    this.moderate = 4,
    this.high = 7,
    this.trendCount = 3,
    this.lookback = const Duration(days: 28),
  }) {
    if (!(moderate > 0 && high > moderate && high <= 10) ||
        trendCount < 3 ||
        lookback <= Duration.zero) {
      throw ArgumentError('Invalid wellness policy');
    }
  }
  final double moderate, high;
  final int trendCount;
  final Duration lookback;
}
