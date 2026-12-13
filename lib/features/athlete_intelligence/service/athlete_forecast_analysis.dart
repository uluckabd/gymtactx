import '../../exercise_catalog/model/exercise.dart';
import '../../workout/model/workout_session.dart';
import '../model/athlete_set_sample.dart';
import '../model/athlete_strength_forecast.dart';
import '../model/athlete_wellness.dart';
import 'athlete_adherence_analyzer.dart';
import 'athlete_goal_analyzer.dart';
import 'athlete_performance_forecaster.dart';
import 'athlete_plateau_analyzer.dart';
import 'athlete_scenario_engine.dart';
import 'athlete_training_response_analyzer.dart';

typedef AthleteForecastReport = ({
  AthleteStrengthForecast forecast,
  AthleteGoalResult? goal,
  ScenarioComparison? comparison,
  TrainingResponse response,
  ForecastValidation? validation,
});

final class AthleteForecastAnalysis {
  const AthleteForecastAnalysis(this.engine, this.detector);
  final StrengthForecastEngine engine;
  final PlateauDetector detector;

  Future<AthleteForecastReport> analyze({
    required Exercise exercise,
    required DateTime reference,
    required Duration horizon,
    required List<AthleteSetSample> samples,
    required List<WorkoutSession> sessions,
    required List<AthleteWellness> reports,
    required String memberId,
    required String? gymId,
    required List<AthletePlanEntry> schedule,
    required bool historyComplete,
    required ForecastPolicy policy,
    required List<AthleteScenario> scenarios,
    required bool validate,
    double? goalKg,
    DateTime? deadline,
  }) async {
    final history = detector.analyze(exercise: exercise, samples: samples);
    final adherence = <int, double>{};
    double? attendance;
    if (historyComplete && schedule.isNotEmpty) {
      final plans = <int, List<AthletePlanEntry>>{};
      final bySession = {for (final s in sessions) s.id: s};
      for (final entry in schedule) {
        if (entry.date.isAfter(reference) ||
            entry.memberId != memberId ||
            entry.gymId != gymId) {
          continue;
        }
        final index =
            reference.difference(entry.date).inDays ~/ policy.responseDays;
        (plans[index] ??= []).add(entry);
      }
      AdherenceReport measure(
        List<AthletePlanEntry> entries,
        List<WorkoutSession> workouts,
      ) => const AthleteAdherenceAnalyzer().analyze(
        memberId: memberId,
        gymId: gymId,
        reference: reference,
        sessions: workouts,
        schedule: entries,
        historyComplete: true,
      );
      final full = measure(schedule, sessions);
      attendance = full.monthly.current.attendancePercent;
      if (full.total.unresolved == 0) {
        for (final pair in plans.entries) {
          final workouts = pair.value
              .map((p) => bySession[p.sessionId])
              .nonNulls
              .toList();
          final value = measure(pair.value, workouts).total.attendancePercent;
          if (value != null) adherence[pair.key] = value;
        }
      }
    }
    final input = (
      history: history,
      reference: reference,
      horizon: horizon,
      policy: policy,
      adherencePercent: attendance,
    );
    final forecast = await engine.forecast(input);
    final goal = goalKg == null
        ? null
        : const AthleteGoalAnalyzer().analyze(
            forecast,
            goalKg,
            deadline: deadline,
          );
    final response = const AthleteTrainingResponseAnalyzer().analyze(
      input: input,
      samples: samples,
      reports: reports.where((r) => r.memberId == memberId),
      adherenceByWindow: adherence,
    );
    ScenarioComparison? comparison;
    if (horizon > Duration.zero && horizon <= Duration(days: policy.maxDays)) {
      final ids = <String>{};
      var volume = 0.0;
      for (final sample in samples) {
        if (reference.difference(sample.performedAt) >=
            Duration(days: policy.baselineDays)) {
          continue;
        }
        ids.add(sample.sessionId);
        volume += sample.volumeKg;
      }
      final age = history.start == null
          ? 0.0
          : reference.difference(history.start!).inMicroseconds /
                Duration.microsecondsPerDay;
      final days = age.clamp(0.0, policy.baselineDays.toDouble());
      final supported =
          days >= policy.minimumBaselineDays &&
          ids.length >= policy.minimumBaselineSessions &&
          volume.isFinite;
      comparison = const AthleteScenarioEngine().compare(
        forecast: forecast,
        initial: (
          weeklySessions: supported ? ids.length * 7 / days : null,
          kgPerSession: supported ? volume / ids.length : null,
          adherencePercent: attendance,
        ),
        scenarios: scenarios,
        response: response,
        goal: goal,
      );
    }
    final validation = validate
        ? await AthleteForecastValidator(engine, detector).validate(
            exercise: exercise,
            samples: samples,
            history: history,
            policy: policy,
          )
        : null;
    return (
      forecast: forecast,
      goal: goal,
      comparison: comparison,
      response: response,
      validation: validation,
    );
  }
}
