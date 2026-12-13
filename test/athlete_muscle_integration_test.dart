import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/data/athlete_local_history_source.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_muscle_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_analysis_service.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/workout/model/workout_exercise.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/model/workout_set.dart';

void main() {
  final period = AthleteMusclePeriod.recent(
    MuscleWindow.last7Days,
    DateTime.utc(2026, 1, 10),
  );
  WorkoutSession workout(String id, WorkoutSessionStatus status) =>
      WorkoutSession(
        id: id,
        title: 'Training',
        type: WorkoutSessionType.free,
        status: status,
        exercises: [
          WorkoutExercise(
            exercise: Exercise(
              id: ExerciseCatalog.benchPress.id,
              name: 'Old name',
              category: ExerciseCategory.strength,
              muscleGroup: MuscleGroup.leg,
            ),
            recommendedSetCount: 4,
            recommendedRepetitions: 12,
            recommendedWeight: 0,
            sets: [
              for (var i = 0; i < 2; i++)
                WorkoutSet(isCompleted: true, repetitions: 12),
              WorkoutSet(weight: 50, repetitions: 12),
              WorkoutSet(
                isCompleted: true,
                repetitions: 12,
                durationSeconds: 30,
              ),
            ],
          ),
        ],
      )..finishedAt = DateTime.utc(2026, 1, 9);

  test(
    'One history read filters duplicate workouts, cancelled and incomplete data',
    () async {
      var reads = 0;
      final source = AthleteLocalHistorySource(
        memberId: 'm',
        gymId: 'g',
        readHistory: () {
          reads++;
          return [
            workout('a', WorkoutSessionStatus.completed),
            workout('a', WorkoutSessionStatus.completed),
            workout('b', WorkoutSessionStatus.cancelled),
            workout('c', WorkoutSessionStatus.active),
          ];
        },
      );
      final service = AthleteAnalysisService(
        source: source,
        memberId: 'm',
        gymId: 'g',
        isCurrent: () => true,
        catalog: ExerciseCatalog.shared,
      );
      final report = await service.analyzeMuscles(period: period);
      expect(reads, 1);
      expect(report.total.current.sets, 2);
      expect(report.total.current.repetitions, 24);
      expect(report.total.current.volumeKg, 0);
      expect(report.groups[MuscleGroup.chest]!.current.sets, 2);
      expect(report.groups[MuscleGroup.leg]!.current.sets, 0);
    },
  );

  test(
    'Store and pending results are isolated on account change and logout',
    () async {
      final session = AppSession();
      addTearDown(session.dispose);
      final service = AthleteAnalysisService.fromSession(session: session);
      session.workoutHistory.saveCompleted(
        workout('a', WorkoutSessionStatus.completed),
      );
      expect(
        (await service.analyzeMuscles(period: period)).total.current.sets,
        2,
      );
      final pending = service.analyzeMuscles(period: period);
      session.startVerified((accountId: 'other', memberId: 'm', gymId: 'g'));
      await expectLater(pending, throwsStateError);
      final current = AthleteAnalysisService.fromSession(session: session);
      expect(
        (await current.analyzeMuscles(period: period)).total.current.sets,
        0,
      );
      final next = current.analyzeMuscles(period: period);
      session.end();
      await expectLater(next, throwsStateError);
    },
  );
}
