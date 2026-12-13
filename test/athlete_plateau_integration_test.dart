import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/data/athlete_local_history_source.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_plateau_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_analysis_service.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/workout/model/workout_exercise.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/model/workout_set.dart';

void main() {
  WorkoutExercise move(Exercise exercise, double weight) => WorkoutExercise(
    exercise: exercise,
    recommendedSetCount: 1,
    recommendedRepetitions: 1,
    recommendedWeight: weight,
    sets: [WorkoutSet(weight: weight, repetitions: 1, isCompleted: true)],
  );
  WorkoutSession workout(int i) => WorkoutSession(
    id: 's$i',
    title: 'Test',
    type: WorkoutSessionType.free,
    status: WorkoutSessionStatus.completed,
    exercises: [
      move(ExerciseCatalog.benchPress, 80),
      move(ExerciseCatalog.squat, 120 - i * 4.0),
      move(ExerciseCatalog.deadlift, 90 + i * 5.0),
      if (i == 0) move(ExerciseCatalog.barbellCurl, 20),
    ],
  )..finishedAt = DateTime.utc(2026, 1, 1 + 7 * i);

  test(
    'One history read, unique workouts, grouped priorities and immutable summary',
    () async {
      var reads = 0;
      final source = AthleteLocalHistorySource(
        memberId: 'm',
        gymId: 'g',
        readHistory: () {
          reads++;
          return [workout(0), for (var i = 5; i >= 0; i--) workout(i)];
        },
      );
      final service = AthleteAnalysisService(
        source: source,
        memberId: 'm',
        gymId: 'g',
        isCurrent: () => true,
        catalog: ExerciseCatalog.shared,
      );
      final summary = await service.analyzeAllPlateaus();
      expect(reads, 1);
      expect(summary.byExercise.length, 4);
      expect(
        summary.withStatus(PlateauStatus.insufficientData).single.exerciseId,
        ExerciseCatalog.barbellCurl.id,
      );
      expect(
        summary.withStatus(PlateauStatus.improving).single.exerciseId,
        ExerciseCatalog.deadlift.id,
      );
      expect(summary.reviewFirst.map((e) => e.exerciseId), [
        ExerciseCatalog.squat.id,
        ExerciseCatalog.benchPress.id,
      ]);
      expect(summary.reviewFirst.last.sessionCount, 6);
      expect(summary.reviewFirst.last.workload!.previous!.sets, 3);
      expect(() => summary.byExercise.clear(), throwsUnsupportedError);
      expect(() => summary.reviewFirst.clear(), throwsUnsupportedError);
      await expectLater(
        service.analyzePlateau(exerciseId: 'Bench Press'),
        throwsArgumentError,
      );
    },
  );

  test('Account change and logout reject pending results', () async {
    final session = AppSession();
    addTearDown(session.dispose);
    final service = AthleteAnalysisService.fromSession(session: session);
    session.workoutHistory.saveCompleted(workout(1));
    final pending = service.analyzeAllPlateaus();
    session.startVerified((accountId: 'a', memberId: 'm', gymId: 'g'));
    await expectLater(pending, throwsStateError);
    final current = AthleteAnalysisService.fromSession(session: session);
    expect((await current.analyzeAllPlateaus()).byExercise, isEmpty);
    final single = current.analyzePlateau(exerciseId: ExerciseCatalog.squat.id);
    session.end();
    await expectLater(single, throwsStateError);
  });
}
