import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_analysis_service.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/workout/model/workout_exercise.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/model/workout_set.dart';

void main() {
  late AppSession session;
  late AthleteAnalysisService service;
  final bench = ExerciseCatalog.benchPress.id;

  WorkoutExercise exercise(Exercise movement, double kg) => WorkoutExercise(
    exercise: movement,
    recommendedSetCount: 1,
    recommendedRepetitions: 3,
    recommendedWeight: kg,
    sets: [WorkoutSet(weight: kg, repetitions: 3, isCompleted: true)],
  );

  setUp(() {
    session = AppSession();
    addTearDown(session.dispose);
    service = AthleteAnalysisService.fromSession(session: session);
    session.workoutHistory.saveCompleted(
      WorkoutSession(
        title: 'Strength',
        type: WorkoutSessionType.free,
        status: WorkoutSessionStatus.completed,
        exercises: [
          exercise(ExerciseCatalog.benchPress, 80),
          exercise(ExerciseCatalog.squat, 120),
        ],
      )..finishedAt = DateTime.utc(2026),
    );
  });

  test('Catalog IDs isolate estimates and results are immutable', () async {
    final results = await service.analyzeAllExercises();
    expect(results.length, 2);
    expect(results[bench]!.currentStrengthKg, closeTo(88, 1e-9));
    expect(
      results[ExerciseCatalog.squat.id]!.currentStrengthKg,
      closeTo(132, 1e-9),
    );
    expect(() => results.clear(), throwsUnsupportedError);
    expect((await service.analyzeExercise(exerciseId: bench)).sessionCount, 1);
    await expectLater(
      service.analyzeExercise(exerciseId: 'Bench Press'),
      throwsArgumentError,
    );
  });

  test('Logout invalidates pending analysis without a new login', () async {
    final pending = service.analyzeExercise(exerciseId: bench);
    session.end();
    await expectLater(pending, throwsStateError);
    expect(
      () => AthleteAnalysisService.fromSession(session: session),
      throwsStateError,
    );
  });

  test('Switching accounts invalidates pending and future requests', () async {
    final pending = service.analyzeAllExercises();
    session.startVerified((
      accountId: 'other',
      gymId: 'gym',
      memberId: 'member',
    ));
    await expectLater(pending, throwsStateError);
    await expectLater(service.analyzeAllExercises(), throwsStateError);
    final current = AthleteAnalysisService.fromSession(session: session);
    expect(await current.analyzeAllExercises(), isEmpty);
  });

  test(
    'Same identity in a new generation invalidates pending analysis',
    () async {
      final pending = service.analyzeExercise(exerciseId: bench);
      session.startVerified(session.identity!);
      await expectLater(pending, throwsStateError);
    },
  );
}
