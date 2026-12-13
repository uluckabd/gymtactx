import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/data/athlete_local_history_source.dart';
import 'package:gymtactx/features/athlete_intelligence/data/athlete_wellness_source.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_wellness.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_analysis_service.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/workout/model/workout_exercise.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/model/workout_set.dart';

class _Reports implements AthleteWellnessSource {
  _Reports(this.values);
  final FutureOr<List<AthleteWellness>> values;
  final requested = Completer<void>();
  @override
  Future<List<AthleteWellness>> loadReports({
    required String memberId,
    required String? gymId,
    required DateTime through,
  }) async {
    if (!requested.isCompleted) requested.complete();
    return values;
  }
}

void main() {
  final now = DateTime.utc(2026, 6, 14, 12);
  DateTime ago(int days) => now.subtract(Duration(days: days));
  WorkoutSession workout(
    int days, {
    double kg = 80,
    int minutes = 60,
    String? id,
    Exercise movement = ExerciseCatalog.benchPress,
  }) =>
      WorkoutSession(
          id: id ?? 's$days',
          title: 'Training',
          type: WorkoutSessionType.free,
          status: WorkoutSessionStatus.completed,
          exercises: [
            WorkoutExercise(
              exercise: movement,
              recommendedSetCount: 1,
              recommendedRepetitions: 5,
              recommendedWeight: kg,
              sets: [
                WorkoutSet(isCompleted: true, weight: kg, repetitions: 5),
                WorkoutSet(weight: kg, repetitions: 5),
              ],
            ),
          ],
        )
        ..startedAt = ago(days).subtract(Duration(minutes: minutes))
        ..elapsedDuration = Duration(minutes: minutes)
        ..finishedAt = ago(days);
  var reads = 0;
  AthleteAnalysisService service(List<WorkoutSession> sessions) =>
      AthleteAnalysisService(
        memberId: 'm',
        gymId: 'g',
        isCurrent: () => true,
        catalog: ExerciseCatalog.shared,
        source: AthleteLocalHistorySource(
          memberId: 'm',
          gymId: 'g',
          readHistory: () {
            reads++;
            return sessions;
          },
        ),
      );
  AthleteWellness fatigue(int days, double value) =>
      AthleteWellness(memberId: 'm', recordedAt: ago(days), fatigue: value);
  test('Sparse fields retain independent timestamps and provenance', () async {
    final result = await service([]).analyzeAssessment(
      reference: now,
      wellness: _Reports([
        AthleteWellness(
          memberId: 'm',
          recordedAt: ago(2),
          origin: WellnessOrigin.wearable,
          sleep: const Duration(hours: 7),
        ),
        AthleteWellness(
          memberId: 'm',
          recordedAt: ago(1),
          energy: 4,
          soreness: 5,
        ),
        fatigue(0, 7),
      ]),
    );
    expect(result.recovery.latest.sleep!.origin, WellnessOrigin.wearable);
    expect(result.fatigue.latest.sleep!.recordedAt, ago(2));
    expect(result.fatigue.latest.energy!.energy, 4);
    expect(result.recovery.latest.soreness!.soreness, 5);
    expect(result.recovery.latest.sleepQuality, isNull);
    expect(result.fatigue.level, FatigueLevel.high);
  });

  setUp(() {
    reads = 0;
  });

  test(
    'UTC days, Monday weeks, streaks, rest, rolling boundaries and duplicate workouts',
    () async {
      final a = workout(0);
      final result = await service([
        a,
        workout(1),
        workout(2),
        workout(7),
        workout(28),
        a,
        workout(-1),
      ]).analyzeAssessment(reference: now);
      final load = result.training;
      expect(reads, 1);
      expect(load.daily[DateTime.utc(2026, 6, 14)]!.volumeKg, 400);
      expect(load.weekly[DateTime.utc(2026, 6, 8)]!.sessions, 3);
      expect(load.total.sessions, 5);
      expect(load.total.duration, const Duration(hours: 5));
      expect(load.total.sets, 5);
      expect(load.total.repetitions, 25);
      expect(load.last7.current.volumeKg, 1200);
      expect(load.last7.volumeDeltaKg, 800);
      expect(load.last7.frequencyDelta, 2);
      expect(load.last28.current.volumeKg, 1600);
      expect(load.last28.previous.volumeKg, 400);
      expect(load.longestStreak, 3);
      expect(load.latestStreak, 3);
      expect(load.restIntervals.last, const Duration(hours: 23));
      expect(() => load.daily.clear(), throwsUnsupportedError);
      expect(result.fatigue.level, FatigueLevel.insufficient);
    },
  );

  test(
    'RPE uses actual minutes, not volume, fatigue or estimated time',
    () async {
      final result =
          await service([
            workout(0, minutes: 45),
            workout(1, minutes: 0),
          ]).analyzeAssessment(
            reference: now,
            wellness: _Reports([
              AthleteWellness(
                memberId: 'm',
                recordedAt: now,
                sessionId: 's0',
                rpe: 8,
                energy: 2,
              ),
              AthleteWellness(
                memberId: 'm',
                recordedAt: ago(1),
                sessionId: 's1',
                rpe: 9,
              ),
              AthleteWellness(
                memberId: 'other',
                recordedAt: now,
                sessionId: 's0',
                rpe: 10,
                fatigue: 10,
              ),
            ]),
          );
      expect(result.training.total.sessionRpe, 360);
      expect(result.training.total.ratedSessions, 1);
      expect(result.training.total.timedSessions, 1);
      expect(result.training.total.volumeKg, 800);
      expect(result.fatigue.level, FatigueLevel.insufficient);
      expect(result.fatigue.reports.last.sleep, isNull);
      expect(result.fatigue.reports.last.energy, 2);
    },
  );

  test(
    'Muscle intervals are between distinct workouts and retain last dates',
    () async {
      final result = await service([
        workout(1),
        workout(2, movement: ExerciseCatalog.squat),
        workout(5),
      ]).analyzeAssessment(reference: now);
      final chest = result.recovery.groups[MuscleGroup.chest]!;
      expect(chest.averageGap, const Duration(days: 4));
      expect(chest.sinceLast, const Duration(days: 1));
      expect(chest.last, ago(1));
      expect(chest.recentVolumeKg, 800);
      expect(result.recovery.overall.averageGap, const Duration(days: 2));
      expect(result.recovery.groups[MuscleGroup.leg]!.averageGap, isNull);
      expect(result.recovery.groups[MuscleGroup.back]!.last, isNull);
    },
  );

  test(
    'Integrated decline and rising reports preserve evidence and dates',
    () async {
      final result =
          await service([
            for (var i = 0; i < 6; i++) workout(i * 4, kg: 80 + i * 5.0),
          ]).analyzeAssessment(
            reference: now,
            wellness: _Reports([
              fatigue(7, 2),
              fatigue(3, 5),
              fatigue(3, 5),
              fatigue(-1, 1),
              AthleteWellness(
                memberId: 'm',
                recordedAt: now,
                fatigue: 8,
                energy: 3,
                soreness: 6,
                sleep: const Duration(hours: 6),
                sleepQuality: 4,
              ),
            ]),
          );
      expect(result.fatigue.level, FatigueLevel.high);
      expect(result.fatigue.trend, FatigueTrend.increasing);
      expect(result.findings.single.exerciseId, ExerciseCatalog.benchPress.id);
      expect(result.findings.single.fatigueEvidence.length, 3);
      expect(result.findings.single.strengthChangePercent, lessThan(0));
      expect(result.recovery.reports.last.soreness, 6);
      expect(result.recovery.reports.last.sleepQuality, 4);
      expect(result.strength.values.single.sessionCount, 6);
      expect(result.plateaus.byExercise.length, 1);
      expect(result.muscles.total.current.sets, 6);
      expect(() => result.findings.clear(), throwsUnsupportedError);
    },
  );

  test('Disjoint changes do not produce a finding', () async {
    final result =
        await service([
          for (var i = 0; i < 6; i++) workout(i + 10, kg: 80 + i * 5.0),
        ]).analyzeAssessment(
          reference: now,
          wellness: _Reports([fatigue(3, 1), fatigue(2, 2), fatigue(1, 3)]),
        );
    expect(result.fatigue.level, FatigueLevel.low);
    expect(result.fatigue.decliningExercises, isNotEmpty);
    expect(result.findings, isEmpty);
  });

  test('Missing, stale and invalid data stay explicit', () async {
    final result = await service(
      [],
    ).analyzeAssessment(reference: now, wellness: _Reports([fatigue(29, 10)]));
    expect(result.fatigue.level, FatigueLevel.insufficient);
    expect(result.training.total.sessionRpe, isNull);
    expect(result.training.total.duration, isNull);
    expect(result.recovery.overall.sinceLast, isNull);
    expect(result.adherence.total.attendancePercent, isNull);
    expect(() => fatigue(0, double.nan), throwsArgumentError);
    expect(() => fatigue(0, 11), throwsArgumentError);
    expect(() => WellnessPolicy(trendCount: 1), throwsArgumentError);
  });

  test('Same-day reports cannot establish a trend', () async {
    final result = await service([]).analyzeAssessment(
      reference: now,
      wellness: _Reports([fatigue(0, 4), fatigue(0, 4), fatigue(0, 4)]),
    );
    expect(result.fatigue.level, FatigueLevel.moderate);
    expect(result.fatigue.trend, FatigueTrend.insufficient);
  });

  test(
    'Account changes and logout invalidate pending requests at both awaits',
    () async {
      final session = AppSession();
      addTearDown(session.dispose);
      session.workoutHistory.saveCompleted(workout(0));
      final old = AthleteAnalysisService.fromSession(session: session);
      final delayed = Completer<List<AthleteWellness>>();
      final source = _Reports(delayed.future);
      final pending = old.analyzeAssessment(reference: now, wellness: source);
      await source.requested.future;
      session.startVerified((accountId: 'a', memberId: 'm', gymId: 'g'));
      delayed.complete([]);
      await expectLater(pending, throwsStateError);
      final current = AthleteAnalysisService.fromSession(session: session);
      expect(
        (await current.analyzeAssessment(
          reference: now,
        )).training.total.sessions,
        0,
      );
      final next = current.analyzeAssessment(reference: now);
      session.end();
      await expectLater(next, throwsStateError);
    },
  );
}
