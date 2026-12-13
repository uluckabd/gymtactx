import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/data/athlete_local_history_source.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_strength_forecast.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_analysis_service.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_performance_forecaster.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_scenario_engine.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/workout/model/workout_exercise.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/model/workout_set.dart';

class _Delayed implements StrengthForecastEngine {
  final started = Completer<void>(), release = Completer<void>();
  @override
  Future<AthleteStrengthForecast> forecast(ForecastInput input) async {
    started.complete();
    await release.future;
    return const AthletePerformanceForecaster().forecast(input);
  }
}

void main() {
  final ref = DateTime.utc(2026, 5, 1);
  final bench = ExerciseCatalog.benchPress.id;
  WorkoutExercise exercise(Exercise e, double kg) => WorkoutExercise(
    exercise: e,
    recommendedSetCount: 1,
    recommendedWeight: kg,
    recommendedRepetitions: 1,
    sets: [WorkoutSet(weight: kg, repetitions: 1, isCompleted: true)],
  );
  WorkoutSession session(int age) => WorkoutSession(
    id: 's$age',
    title: 'Strength',
    type: WorkoutSessionType.free,
    status: WorkoutSessionStatus.completed,
    exercises: [
      exercise(ExerciseCatalog.benchPress, 100 - age.toDouble()),
      exercise(ExerciseCatalog.squat, 200),
    ],
  )..finishedAt = ref.subtract(Duration(days: age * 7));

  test(
    'One read, distinct identities, no future samples or record mutation',
    () async {
      final history = [for (var i = -1; i < 11; i++) session(i), session(0)];
      var reads = 0;
      final service = AthleteAnalysisService(
        source: AthleteLocalHistorySource(
          memberId: 'm',
          gymId: 'g',
          readHistory: () {
            reads++;
            return history;
          },
        ),
        memberId: 'm',
        gymId: 'g',
        isCurrent: () => true,
        catalog: ExerciseCatalog.shared,
      );
      final result = await service.analyzeForecast(
        exerciseId: bench,
        reference: ref,
        horizon: const Duration(days: 14),
        goalKg: 101,
        validate: true,
        scenarios: [
          AthleteScenario(id: 'extra', frequencyFactor: 1.5),
          AthleteScenario(id: 'unknown', adherencePercent: 95),
        ],
      );
      expect(reads, 1);
      expect(result.forecast.sessionCount, 11);
      expect(result.forecast.currentStrengthKg, 100);
      expect(result.validation!.sufficient, isTrue);
      expect(result.comparison!.alternatives['extra']!.sessions, 3);
      expect(result.comparison!.alternatives['unknown']!.sessions, isNull);
      expect(history.first.id, 's-1');
      expect(history[1].exercises.first.sets.single.weight, 100);
      expect(history.length, 13);
      await expectLater(
        service.analyzeForecast(
          exerciseId: 'Bench Press',
          reference: ref,
          horizon: const Duration(days: 7),
        ),
        throwsArgumentError,
      );
    },
  );
  test(
    'Account switch during model execution and logout while reading',
    () async {
      final app = AppSession();
      addTearDown(app.dispose);
      app.workoutHistory.saveCompleted(session(1));
      final service = AthleteAnalysisService.fromSession(session: app);
      final delayed = _Delayed();
      final pending = service.analyzeForecast(
        exerciseId: bench,
        reference: ref,
        horizon: const Duration(days: 7),
        engine: delayed,
      );
      await delayed.started.future;
      app.startVerified((accountId: 'other', memberId: 'm', gymId: 'g'));
      delayed.release.complete();
      await expectLater(pending, throwsStateError);
      final fresh = AthleteAnalysisService.fromSession(session: app);
      final next = fresh.analyzeForecast(
        exerciseId: bench,
        reference: ref,
        horizon: const Duration(days: 7),
      );
      app.end();
      await expectLater(next, throwsStateError);
    },
  );
}
