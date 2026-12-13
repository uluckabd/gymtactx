import 'dart:async';
import 'dart:math';

import 'package:gymtactx/features/athlete_intelligence/model/athlete_plateau_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_set_sample.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_strength_forecast.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_strength_progress.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_plateau_analyzer.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';

abstract interface class StrengthForecastEngine {
  FutureOr<AthleteStrengthForecast> forecast(ForecastInput input);
}

double _days(Duration d) => d.inMicroseconds / Duration.microsecondsPerDay;

final class AthletePerformanceForecaster implements StrengthForecastEngine {
  const AthletePerformanceForecaster();

  @override
  AthleteStrengthForecast forecast(ForecastInput input) {
    final history = input.history;
    final policy = input.policy;
    final points = history.observations;
    final n = points.length;
    final days = _days(input.horizon);
    final limits = <ForecastLimit>{};
    final assumptions = {
      ForecastAssumption.unchangedRoutine,
      ForecastAssumption.dampedTrend,
    };
    AthleteStrengthForecast result([StrengthProjection? value]) =>
        AthleteStrengthForecast(
          input: input,
          projection: value,
          method: ForecastMethod.weightedDateRegression,
          version: '1.0.0',
          level: value == null
              ? ForecastLevel.insufficient
              : n < 2 * policy.minSessions || days > policy.minDays
              ? ForecastLevel.limited
              : ForecastLevel.sufficient,
          limits: limits,
          assumptions: assumptions,
        );
    if (n < policy.minSessions) limits.add(ForecastLimit.tooFewSessions);
    if (days <= 0 || days > policy.maxDays) {
      limits.add(ForecastLimit.unsupportedHorizon);
    }
    if (n == 0) return result();
    final distinctDays = points
        .map(
          (p) =>
              p.date.toUtc().millisecondsSinceEpoch ~/
              Duration.millisecondsPerDay,
        )
        .toSet();
    if (distinctDays.length <
        max(
          policy.minSessions,
          1 + (days / policy.forecastDaysPerInterval).ceil(),
        )) {
      limits.add(ForecastLimit.sparseDates);
    }
    final span = _days(points.last.date.difference(points.first.date));
    final idle = _days(input.reference.difference(points.last.date));
    if (idle < 0 || idle > policy.maxIdleDays) {
      limits.add(ForecastLimit.staleHistory);
    }
    if (span < max(policy.minDays, days + idle)) {
      limits.add(ForecastLimit.shortHistory);
    }
    if (limits.isNotEmpty) return result();
    final current = points.last.estimateKg;
    final adherence = input.adherencePercent;
    if (adherence != null && !(adherence >= 0 && adherence <= 100)) {
      limits.add(ForecastLimit.invalidNumbers);
      return result();
    }
    // Center dates at the last observation. Relative weights halve every decayDays.
    final all = _Regression(), recent = _Regression();
    for (final p in points) {
      final x = _days(p.date.difference(points.last.date));
      all.add(x, p.estimateKg, 1);
      recent.add(x, p.estimateKg, pow(2, x / policy.decayDays).toDouble());
    }
    final long = all.slope, short = recent.slope;
    var slope = (long + 2 * short) / 3;
    if (history.status == PlateauStatus.possiblePlateau) {
      slope = 0;
      limits.add(ForecastLimit.plateau);
      assumptions.add(ForecastAssumption.flatPlateau);
    } else if (history.trend == AthletePerformanceTrend.falling) {
      slope = min(0.0, slope);
    } else if (history.trend == AthletePerformanceTrend.stable) {
      slope = short / 2;
    }
    final frequency = (n - 1) * 7 / span;
    final volume = history.workload?.volumeKg?.percent;
    final frequencyChange = history.workload?.frequency?.percent;
    final shift = max(volume?.abs() ?? 0.0, frequencyChange?.abs() ?? 0.0);
    if (shift > 0) limits.add(ForecastLimit.changedWorkload);
    if (adherence == null) limits.add(ForecastLimit.unknownAdherence);
    // Irregularity widens the descriptive band, never boosts the central estimate.
    final instability =
        1 +
        min(1.0, shift / 100) +
        (adherence == null ? 0 : (100 - adherence) / 100);
    final residual = all.residual;
    final cap = current * policy.maxChangeFraction;
    final exposure = policy.decayDays * (1 - exp(-days / policy.decayDays));
    final delta = (slope * exposure).clamp(-cap, cap).toDouble();
    final expected = current + delta;
    final scale = max(residual, current / sqrt(n) * policy.bandFloorFraction);
    final width =
        scale * sqrt(1 + (days + idle) / (span / (n - 1))) * instability;
    final upper = expected + width;
    final pct = delta / current * 100;
    if (current <= 0 ||
        ![
          long,
          short,
          slope,
          residual,
          frequency,
          expected,
          upper,
          pct,
        ].every((v) => v.isFinite)) {
      limits.add(ForecastLimit.invalidNumbers);
      return result();
    }
    limits.addAll([
      ForecastLimit.uncalibratedRange,
      ForecastLimit.extrapolation,
    ]);
    return result((
      expectedKg: expected,
      lowerKg: max(0.0, expected - width),
      upperKg: upper,
      changeKg: delta,
      changePercent: pct,
      residualKg: residual,
      dailySlopeKg: slope,
      longSlopeKg: long,
      recentSlopeKg: short,
      weeklyFrequency: frequency,
    ));
  }
}

// Weighted online centered moments avoid subtracting large date timestamps.
final class _Regression {
  double weight = 0, xMean = 0, yMean = 0, xx = 0, xy = 0, yy = 0;
  void add(double x, double y, double w) {
    if (w == 0) return;
    weight += w;
    final dx = x - xMean, dy = y - yMean;
    xMean += dx * w / weight;
    yMean += dy * w / weight;
    xx += w * dx * (x - xMean);
    xy += w * dx * (y - yMean);
    yy += w * dy * (y - yMean);
  }

  double get slope => xx > 0 ? xy / xx : 0;
  double get residual => sqrt(max(0.0, (yy - slope * xy) / (weight - 2)));
}

final class AthleteForecastValidator {
  const AthleteForecastValidator(this.engine, this.detector);
  final StrengthForecastEngine engine;
  final PlateauDetector detector;

  /// Expanding training prefixes. No full-history features or later adherence.
  Future<ForecastValidation> validate({
    required Exercise exercise,
    required List<AthleteSetSample> samples,
    required AthletePlateauAnalysis history,
    required ForecastPolicy policy,
  }) async {
    final points = history.observations;
    final trials = <ForecastTrial>[];
    var absolute = 0.0, relative = 0.0;
    var baselineAbsolute = 0.0, baselineRelative = 0.0;
    if (history.exerciseId != exercise.id) {
      throw ArgumentError('Validation exercise mismatch');
    }
    for (
      var i = max(policy.minSessions, points.length - policy.validationLimit);
      i < points.length;
      i++
    ) {
      final cutoff = points[i - 1].date;
      final target = points[i];
      if (!target.date.isAfter(cutoff)) continue;
      final prefix = detector.analyze(
        exercise: exercise,
        samples: samples.where((s) => !s.performedAt.isAfter(cutoff)),
      );
      final forecast = await engine.forecast((
        history: prefix,
        reference: cutoff,
        horizon: target.date.difference(cutoff),
        adherencePercent: null,
        policy: policy,
      ));
      final predicted = forecast.projection?.expectedKg;
      final last = prefix.currentStrengthKg;
      if (predicted == null ||
          !predicted.isFinite ||
          predicted <= 0 ||
          last == null ||
          !last.isFinite ||
          target.estimateKg <= 0) {
        continue;
      }
      final error = (predicted - target.estimateKg).abs();
      final ratio = error / target.estimateKg * 100;
      final baselineError = (last - target.estimateKg).abs();
      if (!error.isFinite) continue;
      trials.add((
        cutoff: cutoff,
        target: target.date,
        lastValueKg: last,
        expectedKg: predicted,
        observedKg: target.estimateKg,
      ));
      absolute += (error - absolute) / trials.length;
      relative += (ratio - relative) / trials.length;
      baselineAbsolute += (baselineError - baselineAbsolute) / trials.length;
      baselineRelative +=
          (baselineError / target.estimateKg * 100 - baselineRelative) /
          trials.length;
    }
    final enough = trials.length >= policy.minValidation;
    return ForecastValidation(
      trials,
      enough ? absolute : null,
      enough && relative.isFinite ? relative : null,
      lastValueMaeKg: enough ? baselineAbsolute : null,
      lastValueMape: enough && baselineRelative.isFinite
          ? baselineRelative
          : null,
    );
  }
}
