import 'dart:math';

import 'package:gymtactx/features/athlete_intelligence/model/athlete_strength_forecast.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_goal_analyzer.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_training_response_analyzer.dart';

enum ScenarioLimit {
  missingBaseline,
  missingAdherence,
  differentAssumptions,
  noValidatedStrengthEffect,
  invalidNumbers,
}

enum ScenarioAssumption {
  constantVolumePerSession,
  uniformSchedule,
  proportionalAttendance,
}

final class AthleteScenario {
  AthleteScenario({
    required this.id,
    this.frequencyFactor = 1,
    this.volumePerSessionFactor = 1,
    this.adherencePercent,
    this.pause = Duration.zero,
  }) {
    if (id.trim().isEmpty ||
        !frequencyFactor.isFinite ||
        frequencyFactor < 0 ||
        !volumePerSessionFactor.isFinite ||
        volumePerSessionFactor < 0 ||
        (adherencePercent != null &&
            !(adherencePercent! >= 0 && adherencePercent! <= 100)) ||
        pause.isNegative) {
      throw ArgumentError('Invalid scenario');
    }
  }
  final String id;
  final double frequencyFactor, volumePerSessionFactor;
  final double? adherencePercent;
  final Duration pause;
}

typedef ScenarioBaseline = ({
  double? weeklySessions,
  double? kgPerSession,
  double? adherencePercent,
});
typedef ScenarioResult = ({
  AthleteScenario scenario,
  ScenarioBaseline initial,
  double? weeklySessions,
  double? sessions,
  double? volumeKg,
  double? adherencePercent,
  double? sessionDelta,
  double? volumeDeltaKg,
  double? weeklyDelta,
  double? adherenceDeltaPoints,
  AthleteStrengthForecast? strength,
  AthleteGoalResult? goal,
  ForecastLevel level,
  Set<ScenarioLimit> limits,
  Set<ScenarioAssumption> assumptions,
});

final class ScenarioComparison {
  ScenarioComparison(
    this.baseline,
    Map<String, ScenarioResult> alternatives,
    this.response,
  ) : alternatives = Map.unmodifiable(alternatives);
  final ScenarioResult baseline;
  final Map<String, ScenarioResult> alternatives;
  final TrainingResponse response;
  bool get directlyComparable =>
      alternatives.values.every((s) => s.limits.isEmpty);
}

final class AthleteScenarioEngine {
  const AthleteScenarioEngine();
  ScenarioComparison compare({
    required AthleteStrengthForecast forecast,
    required ScenarioBaseline initial,
    required Iterable<AthleteScenario> scenarios,
    required TrainingResponse response,
    AthleteGoalResult? goal,
  }) {
    final horizon = forecast.input.horizon;
    if (horizon <= Duration.zero ||
        horizon > Duration(days: forecast.input.policy.maxDays)) {
      throw ArgumentError('Unsupported scenario duration');
    }
    final weeks = horizon.inMicroseconds / (7 * Duration.microsecondsPerDay);
    final initialAttendance = initial.adherencePercent;
    if (initialAttendance != null &&
        !(initialAttendance >= 0 && initialAttendance <= 100)) {
      throw ArgumentError('Invalid baseline adherence');
    }
    ScenarioResult run(AthleteScenario s, ScenarioResult? base) {
      final limits = <ScenarioLimit>{};
      final assumptions = {
        ScenarioAssumption.uniformSchedule,
        ScenarioAssumption.constantVolumePerSession,
      };
      final attendance = s.adherencePercent ?? initial.adherencePercent;
      final previous = initial.adherencePercent;
      final changed =
          s.frequencyFactor != 1 ||
          s.volumePerSessionFactor != 1 ||
          attendance != previous ||
          s.pause > Duration.zero;
      if (changed) {
        limits.addAll([
          ScenarioLimit.differentAssumptions,
          ScenarioLimit.noValidatedStrengthEffect,
        ]);
      }
      final rate = initial.weeklySessions, kg = initial.kgPerSession;
      double? count, volume, weekly;
      if (rate == null ||
          kg == null ||
          rate < 0 ||
          kg < 0 ||
          !rate.isFinite ||
          !kg.isFinite) {
        limits.add(ScenarioLimit.missingBaseline);
      } else if (attendance != previous &&
          (previous == null || previous <= 0)) {
        limits.add(ScenarioLimit.missingAdherence);
      } else {
        final ratio = attendance == previous ? 1.0 : attendance! / previous!;
        if (attendance != previous) {
          assumptions.add(ScenarioAssumption.proportionalAttendance);
        }
        final active = max(
          0.0,
          1 - s.pause.inMicroseconds / horizon.inMicroseconds,
        );
        final w = rate * s.frequencyFactor * ratio * active;
        final v = w * weeks * kg * s.volumePerSessionFactor;
        if (w.isFinite && (w * weeks).isFinite && v.isFinite) {
          weekly = w;
          count = w * weeks;
          volume = v;
        } else {
          limits.add(ScenarioLimit.invalidNumbers);
        }
      }
      double? difference(double? a, double? b) =>
          a == null || b == null ? null : a - b;
      return (
        scenario: s,
        initial: initial,
        weeklySessions: weekly,
        sessions: count,
        volumeKg: volume,
        adherencePercent: attendance,
        sessionDelta: difference(count, base == null ? count : base.sessions),
        weeklyDelta: difference(
          weekly,
          base == null ? weekly : base.weeklySessions,
        ),
        volumeDeltaKg: difference(
          volume,
          base == null ? volume : base.volumeKg,
        ),
        adherenceDeltaPoints: difference(attendance, previous),
        strength: changed ? null : forecast,
        goal: changed ? null : goal,
        level: count == null
            ? ForecastLevel.insufficient
            : changed
            ? ForecastLevel.limited
            : forecast.level,
        limits: Set<ScenarioLimit>.unmodifiable(limits),
        assumptions: Set<ScenarioAssumption>.unmodifiable(assumptions),
      );
    }

    final baseline = run(AthleteScenario(id: 'current'), null);
    final results = <String, ScenarioResult>{};
    for (final s in scenarios) {
      if (s.id == 'current' || results.containsKey(s.id)) {
        throw ArgumentError('Duplicate scenario ID');
      }
      results[s.id] = run(s, baseline);
    }
    return ScenarioComparison(baseline, results, response);
  }
}
