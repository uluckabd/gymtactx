import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/data/athlete_local_history_source.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/workout/data/workout_history_store.dart';
import 'package:gymtactx/features/workout/model/workout_exercise.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/model/workout_set.dart';

void main() {
  WorkoutSession createSession() {
    return WorkoutSession(
      title: 'Test Workout',
      type: WorkoutSessionType.planned,
      status: WorkoutSessionStatus.completed,
      exercises: [
        WorkoutExercise(
          exercise: Exercise(
            id: 'bench_press',
            name: 'Bench Press',
            category: ExerciseCategory.strength,
            muscleGroup: MuscleGroup.chest,
          ),
          recommendedSetCount: 1,
          recommendedRepetitions: 8,
          recommendedWeight: 80,
          sets: [WorkoutSet(weight: 80, repetitions: 8, isCompleted: true)],
        ),
      ],
    )..finishedAt = DateTime(2026, 12, 13);
  }

  test('Yeni antrenman analiz kaynağına yansır', () async {
    final store = WorkoutHistoryStore();

    final source = AthleteLocalHistorySource.fromStore(
      memberId: 'member_1',
      gymId: 'gym_1',
      store: store,
      isCurrent: () => true,
    );

    final before = await source.loadSamples(
      memberId: 'member_1',
      gymId: 'gym_1',
    );

    expect(before, isEmpty);

    store.saveCompleted(createSession());

    final after = await source.loadSamples(
      memberId: 'member_1',
      gymId: 'gym_1',
    );

    expect(after.length, 1);
    expect(after.first.weightKg, 80);
    expect(after.first.volumeKg, 640);
  });

  test('Geçmiş antrenman verisi korunur', () async {
    final store = WorkoutHistoryStore();
    final session = createSession();

    store.saveCompleted(session);

    session.exercises.first.sets.first.weight = 100;

    final source = AthleteLocalHistorySource.fromStore(
      memberId: 'member_1',
      gymId: 'gym_1',
      store: store,
      isCurrent: () => true,
    );

    final samples = await source.loadSamples(
      memberId: 'member_1',
      gymId: 'gym_1',
    );

    expect(samples.first.weightKg, 80);
  });

  test('Oturum sona erdiğinde veri okunamaz', () async {
    final store = WorkoutHistoryStore();
    var isActive = true;

    final source = AthleteLocalHistorySource.fromStore(
      memberId: 'member_1',
      gymId: 'gym_1',
      store: store,
      isCurrent: () => isActive,
    );

    isActive = false;

    await expectLater(
      source.loadSamples(memberId: 'member_1', gymId: 'gym_1'),
      throwsStateError,
    );
  });
  test('Yeni oturum eski antrenman geçmişini kullanmaz', () async {
    final session = AppSession();
    addTearDown(session.dispose);

    session.startVerified((
      accountId: 'account_1',
      gymId: 'gym_1',
      memberId: 'member_1',
    ));

    final oldStore = session.workoutHistory;

    oldStore.saveCompleted(createSession());

    final oldSource = AthleteLocalHistorySource.fromSession(session: session);

    session.startVerified((
      accountId: 'account_2',
      gymId: 'gym_1',
      memberId: 'member_2',
    ));

    expect(session.workoutHistory, isNot(same(oldStore)));
    expect(session.workoutHistory.sessions, isEmpty);

    await expectLater(
      oldSource.loadSamples(memberId: 'member_1', gymId: 'gym_1'),
      throwsStateError,
    );
  });

  test('Aktif oturum olmadan analiz kaynağı oluşturulamaz', () {
    final session = AppSession();
    addTearDown(session.dispose);

    session.end();

    expect(
      () => AthleteLocalHistorySource.fromSession(session: session),
      throwsStateError,
    );
  });
}
