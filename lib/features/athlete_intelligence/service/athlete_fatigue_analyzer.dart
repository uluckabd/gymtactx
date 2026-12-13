import '../model/athlete_wellness.dart';
import '../model/athlete_strength_progress.dart';
import 'athlete_training_load_analyzer.dart';

typedef FatigueReport = ({
  FatigueLevel level,
  FatigueTrend trend,
  WellnessEvidence latest,
  List<AthleteWellness> reports,
  List<AthleteWellness> trendEvidence,
  LoadComparison load,
  Duration? latestRest,
  Map<String, double> decliningExercises,
});

final class AthleteFatigueAnalyzer {
  const AthleteFatigueAnalyzer();
  FatigueReport analyze({
    required WellnessPolicy policy,
    required DateTime reference,
    required List<AthleteWellness> reports,
    required TrainingLoadReport training,
    required Map<String, AthleteStrengthProgress> strength,
  }) {
    final recent =
        reports
            .where(
              (r) =>
                  !r.recordedAt.isAfter(reference) &&
                  reference.difference(r.recordedAt) < policy.lookback,
            )
            .toList()
          ..sort((a, b) => a.recordedAt.compareTo(b.recordedAt));
    final daily = <DateTime, AthleteWellness>{};
    for (final r in recent) {
      if (r.fatigue != null) daily[utcDay(r.recordedAt)] = r;
    }
    final evidence = daily.values
        .skip(
          daily.length > policy.trendCount
              ? daily.length - policy.trendCount
              : 0,
        )
        .toList();
    final last = evidence.lastOrNull?.fatigue;
    final level = last == null
        ? FatigueLevel.insufficient
        : last >= policy.high
        ? FatigueLevel.high
        : last >= policy.moderate
        ? FatigueLevel.moderate
        : FatigueLevel.low;
    var trend = FatigueTrend.insufficient;
    if (evidence.length == policy.trendCount) {
      trend = FatigueTrend.increasing;
      for (var i = 1; i < evidence.length; i++) {
        if (evidence[i].fatigue! <= evidence[i - 1].fatigue!) {
          trend = FatigueTrend.notIncreasing;
        }
      }
    }
    final declines = <String, double>{};
    for (final entry in strength.entries) {
      final progress = entry.value;
      if (progress.trend == AthletePerformanceTrend.falling &&
          reference.difference(
                progress
                    .points[progress.sessionCount -
                        AthleteTrendPolicy.minimumSessions]
                    .recordedAt,
              ) <
              policy.lookback) {
        declines[entry.key] = progress.recentChangePercentage!;
      }
    }
    return (
      level: level,
      trend: trend,
      latest: (
        fatigue: evidence.lastOrNull,
        sleep: recent.reversed.where((r) => r.sleep != null).firstOrNull,
        sleepQuality: recent.reversed
            .where((r) => r.sleepQuality != null)
            .firstOrNull,
        soreness: recent.reversed.where((r) => r.soreness != null).firstOrNull,
        energy: recent.reversed.where((r) => r.energy != null).firstOrNull,
      ),
      reports: List<AthleteWellness>.unmodifiable(recent),
      trendEvidence: List<AthleteWellness>.unmodifiable(evidence),
      load: training.last7,
      latestRest: training.restIntervals.lastOrNull,
      decliningExercises: Map<String, double>.unmodifiable(declines),
    );
  }
}
