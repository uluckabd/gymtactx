import '../../exercise_catalog/model/exercise.dart';
import '../model/athlete_muscle_analysis.dart';
import '../model/athlete_plateau_analysis.dart';
import '../model/athlete_set_sample.dart';
import '../model/athlete_strength_point.dart';
import '../model/athlete_strength_progress.dart';
import 'athlete_muscle_analyzer.dart';
import 'athlete_strength_analyzer.dart';

abstract interface class PlateauDetector {
  AthletePlateauAnalysis analyze({
    required Exercise exercise,
    required Iterable<AthleteSetSample> samples,
  });
}

final class AthletePlateauAnalyzer implements PlateauDetector {
  AthletePlateauAnalyzer({
    PlateauPolicy? policy,
    this.strength = const AthleteStrengthAnalyzer(),
  }) : policy = policy ?? PlateauPolicy();
  final PlateauPolicy policy;
  final AthleteStrengthAnalyzer strength;

  static bool supports(Exercise exercise) =>
      exercise.category == ExerciseCategory.strength &&
      (exercise.duration ?? 0) <= 0;

  double? _percent(double delta, double base) {
    final value = delta / base * 100;
    return value.isFinite ? value : null;
  }

  AthletePerformanceTrend _trend(double? value) =>
      AthleteStrengthProgress.classifyTrend(
        value,
        thresholdPercentage: policy.thresholdPercent,
      );

  @override
  AthletePlateauAnalysis analyze({
    required Exercise exercise,
    required Iterable<AthleteSetSample> samples,
  }) {
    if (!supports(exercise)) throw ArgumentError.value(exercise.id, 'exercise');
    final sets = <AthleteSetSample>[];
    final best = <String, AthleteSetSample>{};
    final estimates = <String, double>{};
    for (final set in samples) {
      if (set.exerciseId != exercise.id ||
          !set.isValid ||
          !set.volumeKg.isFinite) {
        continue;
      }
      sets.add(set);
      final kg = strength.estimateOneRepMax(set);
      if (kg == null || kg <= (estimates[set.sessionId] ?? 0)) continue;
      estimates[set.sessionId] = kg;
      best[set.sessionId] = set;
    }
    final progress = AthleteStrengthProgress(
      exerciseId: exercise.id,
      points: best.values.map(
        (set) => AthleteStrengthPoint(
          sessionId: set.sessionId,
          exerciseId: exercise.id,
          recordedAt: set.performedAt,
          estimatedOneRepMaxKg: estimates[set.sessionId]!,
        ),
      ),
    );
    final data = <PlateauObservation>[
      for (final point in progress.points)
        (
          sessionId: point.sessionId,
          date: point.recordedAt.toUtc(),
          estimateKg: point.estimatedOneRepMaxKg,
          loadKg: best[point.sessionId]!.weightKg,
          reps: best[point.sessionId]!.repetitions,
        ),
    ];
    final n = data.length;
    final reasons = <PlateauReason>{};
    final span = n < 2
        ? Duration.zero
        : data.last.date.difference(data.first.date);
    if (n < policy.minimumSessions) reasons.add(PlateauReason.tooFewSessions);
    if (span < policy.minimumSpan) reasons.add(PlateauReason.shortSpan);
    final enough = reasons.isEmpty;
    Duration? gap;
    int? gain;
    var repGain = false;
    for (var i = 1; i < n; i++) {
      final distance = data[i].date.difference(data[i - 1].date);
      if (gap == null || distance > gap) gap = distance;
      final anchor = data[gain ?? 0];
      final now = data[i];
      final extra = now.loadKg == anchor.loadKg && now.reps > anchor.reps;
      if (extra ||
          _trend(
                _percent(now.estimateKg - anchor.estimateKg, anchor.estimateKg),
              ) ==
              AthletePerformanceTrend.rising) {
        gain = i;
        repGain = extra;
      }
    }
    if (gap != null && gap >= policy.longGap) {
      reasons.add(PlateauReason.longGap);
    }

    // Split the observed interval into adjacent equal UTC windows.
    AthleteMusclePeriod? period;
    MuscleComparison? workload;
    if (span > Duration.zero) {
      final end = data.last.date.add(const Duration(microseconds: 1));
      period = AthleteMusclePeriod.custom(
        end.subtract(Duration(microseconds: span.inMicroseconds ~/ 2 + 1)),
        end,
      );
      workload = const AthleteMuscleAnalyzer()
          .analyze(period: period, exercises: [exercise], samples: sets)
          .total;
      if ((workload.frequency?.delta ?? 0) < 0) {
        reasons.add(PlateauReason.lowerFrequency);
      }
      if ((workload.volumeKg?.delta ?? 0) < 0) {
        reasons.add(PlateauReason.lowerVolume);
      }
      if (workload.previous != null &&
          (workload.sets!.delta != 0 ||
              workload.repetitions!.delta != 0 ||
              workload.frequency!.delta != 0)) {
        reasons.add(PlateauReason.changedRoutine);
      }
    }

    double? delta = progress.recentChangeKg;
    double? percent = progress.recentChangePercentage;
    if (n == 5) {
      final base = data[0].estimateKg / 2 + data[1].estimateKg / 2;
      delta = data[3].estimateKg / 2 + data[4].estimateKg / 2 - base;
      percent = _percent(delta, base);
    }
    final trend = _trend(percent);
    double? prior;
    if (n >=
        AthleteTrendPolicy.minimumSessions + AthleteTrendPolicy.windowSize) {
      prior = AthleteStrengthProgress(
        exerciseId: exercise.id,
        points: progress.points.sublist(
          n - 3 * AthleteTrendPolicy.windowSize,
          n - AthleteTrendPolicy.windowSize,
        ),
      ).recentChangePercentage;
      if (_trend(prior) == AthletePerformanceTrend.rising &&
          percent != null &&
          percent < prior!) {
        reasons.add(PlateauReason.slowerProgress);
      }
    }
    var status = PlateauStatus.insufficientData;
    if (enough && percent == null) reasons.add(PlateauReason.invalidChange);
    if (enough && percent != null) {
      final recent = data.sublist(n - AthleteTrendPolicy.windowSize);
      final last = data.last;
      final previous = data[n - 2];
      final base = n == 5
          ? data[0].estimateKg / 2 + data[1].estimateKg / 2
          : _median(
              data.sublist(
                n - AthleteTrendPolicy.minimumSessions,
                n - AthleteTrendPolicy.windowSize,
              ),
            );
      AthletePerformanceTrend relative(PlateauObservation p) =>
          _trend(_percent(p.estimateKg - base, base));
      final drops = recent
          .where((p) => relative(p) == AthletePerformanceTrend.falling)
          .length;
      final repeated = recent.every(
        (p) => p.loadKg == last.loadKg && p.reps == last.reps,
      );
      if (repeated) reasons.add(PlateauReason.repeatedPerformance);
      final quiet = last.date.difference(data[gain ?? 0].date);
      final stalled =
          quiet >= policy.minimumSpan &&
          n - (gain ?? 0) >= policy.minimumSessions;
      final recovered = gain == n - 1 && last.estimateKg > previous.estimateKg;
      // A rise before the latest window can still lift its median.
      final recentGain =
          gain != null && gain >= n - AthleteTrendPolicy.windowSize;
      if (recovered ||
          (recentGain &&
              trend == AthletePerformanceTrend.rising &&
              relative(last) == AthletePerformanceTrend.rising)) {
        status = PlateauStatus.improving;
        reasons.add(
          repGain && gain != null && gain >= n - 2
              ? PlateauReason.moreRepsAtSameLoad
              : PlateauReason.strengthGain,
        );
      } else if (trend == AthletePerformanceTrend.falling &&
          drops >= 2 &&
          relative(last) == AthletePerformanceTrend.falling) {
        status = PlateauStatus.declining;
        reasons.add(PlateauReason.sustainedDecline);
      } else if (drops == 1) {
        status = PlateauStatus.stable;
        reasons.add(PlateauReason.isolatedDrop);
      } else if (stalled &&
          trend == AthletePerformanceTrend.stable &&
          recent.every((p) => relative(p) == AthletePerformanceTrend.stable)) {
        status = PlateauStatus.possiblePlateau;
        reasons.add(PlateauReason.noRecentGain);
      } else {
        status = PlateauStatus.stable;
        if (!repeated) reasons.add(PlateauReason.mixedPerformance);
      }
    }
    return AthletePlateauAnalysis(
      exerciseId: exercise.id,
      status: status,
      level: status == PlateauStatus.insufficientData
          ? PlateauDataLevel.insufficient
          : n < AthleteTrendPolicy.minimumSessions
          ? PlateauDataLevel.limited
          : PlateauDataLevel.sufficient,
      policy: policy,
      method: PlateauMethod.rules,
      version: '1.0.0',
      observations: data,
      reasons: reasons,
      trend: trend,
      changeKg: delta,
      changePercent: percent,
      lastGainIndex: gain,
      longestGap: gap,
      workload: workload,
      workloadPeriod: period,
      priorChangePercent: prior,
    );
  }

  double _median(List<PlateauObservation> points) {
    final values = points.map((p) => p.estimateKg).toList()..sort();
    return values[values.length ~/ 2];
  }
}
