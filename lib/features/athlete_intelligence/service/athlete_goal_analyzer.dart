import 'dart:math';
import '../model/athlete_plateau_analysis.dart';
import '../model/athlete_strength_forecast.dart';
import '../model/athlete_strength_progress.dart';

enum GoalStatus { invalid, achieved, unsupported, projected }

enum GoalDeadline { unknown, within, after, alreadyReached }

typedef AthleteGoalResult = ({
  String exerciseId,
  double? goalKg,
  double? remainingKg,
  AthletePerformanceTrend trend,
  GoalStatus status,
  Duration? estimatedTime,
  DateTime? projectedDate,
  DateTime? deadline,
  GoalDeadline evaluation,
});

final class AthleteGoalAnalyzer {
  const AthleteGoalAnalyzer();

  AthleteGoalResult analyze(
    AthleteStrengthForecast forecast,
    double goalKg, {
    DateTime? deadline,
  }) {
    final history = forecast.input.history;
    final current = forecast.currentStrengthKg;
    final valid = goalKg.isFinite && goalKg > 0;
    final remaining = valid && current != null
        ? max(0.0, goalKg - current)
        : null;
    final projection = forecast.projection;
    var status = valid ? GoalStatus.unsupported : GoalStatus.invalid;
    Duration? time;
    var evaluation = GoalDeadline.unknown;
    if (remaining == 0) {
      status = GoalStatus.achieved;
      time = Duration.zero;
      evaluation = GoalDeadline.alreadyReached;
    } else if (remaining != null &&
        projection != null &&
        history.status == PlateauStatus.improving &&
        history.trend == AthletePerformanceTrend.rising &&
        projection.dailySlopeKg > 0 &&
        goalKg <= projection.expectedKg) {
      // Invert the same damped curve, only inside its supported forecast.
      final decay = forecast.input.policy.decayDays;
      final ratio = remaining / (projection.dailySlopeKg * decay);
      if (ratio > 0 && ratio < 1) {
        final days = -decay * log(1 - ratio);
        time = Duration(
          microseconds: min(
            forecast.input.horizon.inMicroseconds,
            (days * Duration.microsecondsPerDay).ceil(),
          ),
        );
        status = GoalStatus.projected;
        if (deadline != null) {
          evaluation = forecast.start.add(time).isAfter(deadline)
              ? GoalDeadline.after
              : GoalDeadline.within;
        }
      }
    }
    return (
      exerciseId: forecast.exerciseId,
      goalKg: valid ? goalKg : null,
      remainingKg: remaining,
      trend: history.trend,
      status: status,
      estimatedTime: time,
      projectedDate: status == GoalStatus.projected
          ? forecast.start.add(time!)
          : null,
      deadline: deadline?.toUtc(),
      evaluation: evaluation,
    );
  }
}
