import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_muscle_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_set_sample.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_muscle_analyzer.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';

void main() {
  final end = DateTime.utc(2026, 3, 15);
  final week = AthleteMusclePeriod.recent(MuscleWindow.last7Days, end);
  const bench = ExerciseCatalog.benchPress;
  const squat = ExerciseCatalog.squat;
  const press = ExerciseCatalog.dumbbellPress;
  const cardio = Exercise(
    id: 'c',
    name: 'Bench Press',
    category: ExerciseCategory.cardio,
  );
  const timed = Exercise(
    id: 't',
    name: 'Hold',
    category: ExerciseCategory.core,
    duration: 30,
  );
  const unknown = Exercise(
    id: 'u',
    name: 'Bench Press',
    category: ExerciseCategory.core,
  );
  AthleteSetSample sample(
    String id,
    int days, {
    double kg = 10,
    int reps = 5,
  }) => AthleteSetSample(
    sessionId: 'session$days',
    exerciseId: id,
    performedAt: end.subtract(Duration(days: days)),
    weightKg: kg,
    repetitions: reps,
  );
  AthleteMuscleAnalysis analyze(
    List<AthleteSetSample> samples, [
    AthleteMusclePeriod? period,
  ]) => const AthleteMuscleAnalyzer().analyze(
    samples: samples,
    exercises: const [bench, squat, press, cardio, timed, unknown],
    period: period ?? week,
  );

  test('Primary groups, frequency, volume, recency, shares and changes', () {
    final report = analyze([
      sample(bench.id, 1),
      sample(press.id, 1, kg: 0, reps: 12),
      sample(bench.id, 7),
      sample(squat.id, 1),
      sample(bench.id, 14),
      sample(squat.id, 8),
      sample(bench.id, 15),
      sample(bench.id, 0),
    ]);
    final chest = report.groups[MuscleGroup.chest]!;
    expect(chest.current.sets, 3);
    expect(chest.current.repetitions, 22);
    expect(chest.current.volumeKg, 100);
    expect(chest.current.exerciseCount, 2);
    expect(chest.current.sessionCount, 2);
    expect(chest.current.lastWorkedAt, DateTime.utc(2026, 3, 14));
    expect(chest.current.setSharePercent, 75);
    expect(chest.shareChangePoints, 25);
    expect(chest.sets, (delta: 2, percent: 200.0));
    expect(chest.repetitions, (delta: 17, percent: 340.0));
    expect(chest.volumeKg, (delta: 50.0, percent: 100.0));
    expect(chest.frequency, (delta: 1, percent: 100.0));
    expect(report.total.current.sessionCount, 2);
    expect(report.total.current.volumeKg, 150);
    expect(report.mostTrained, [MuscleGroup.chest]);
    expect(report.leastTrained, [MuscleGroup.leg]);
    expect(report.untrained.length, MuscleGroup.values.length - 2);
    expect(() => report.groups.clear(), throwsUnsupportedError);
  });

  test(
    'Missing groups keep a separate share and cardio and timed sets are excluded',
    () {
      final report = analyze([
        sample('c', 1),
        sample('t', 1),
        sample('u', 1),
        sample('missing', 1),
        sample(bench.id, 1),
        sample(squat.id, 1),
      ]);
      expect(report.unassignedSetsByExercise, {'u': 1, 'missing': 1});
      expect(report.unassigned.current.setSharePercent, 50);
      expect(report.total.current.sets, 4);
      expect(
        report.mostTrained,
        unorderedEquals([MuscleGroup.chest, MuscleGroup.leg]),
      );
      expect(
        () => report.unassignedSetsByExercise.clear(),
        throwsUnsupportedError,
      );
    },
  );

  test('Zero baseline avoids invalid relative changes', () {
    final report = analyze([
      sample(bench.id, 8, kg: 0),
      sample(bench.id, 1),
      sample(squat.id, 2),
    ]);
    expect(report.groups[MuscleGroup.chest]!.volumeKg!.percent, isNull);
    expect(report.groups[MuscleGroup.leg]!.sets!.percent, isNull);
    expect(report.groups[MuscleGroup.leg]!.shareChangePoints, 50);
  });

  test('Invalid samples and empty history have no shares or comparisons', () {
    for (final report in [
      analyze([]),
      analyze([
        sample('', 1),
        sample('u', 1, kg: double.nan),
        sample('u', 1, kg: double.maxFinite),
        sample('u', 1, kg: -1),
        sample('u', 1, reps: 0),
      ]),
    ]) {
      expect(report.total.current.sets, 0);
      expect(report.total.current.setSharePercent, isNull);
      expect(report.total.sets, isNull);
      expect(report.untrained, MuscleGroup.values);
      expect(report.leastTrained, isEmpty);
      expect(report.mostTrained, isEmpty);
    }
  });

  test('Rolling intervals partition samples without overlap', () {
    for (final window in MuscleWindow.values) {
      final period = AthleteMusclePeriod.recent(window, end.toLocal());
      final report = analyze([
        for (final i in [
          0,
          1,
          window.days,
          window.days + 1,
          2 * window.days,
          2 * window.days + 1,
        ])
          sample(bench.id, i),
      ], period);
      expect(report.total.current.sets, 2);
      expect(report.total.previous!.sets, 2);
    }
  });

  test('Custom offset boundaries and all time', () {
    final period = AthleteMusclePeriod.custom(
      DateTime.parse('2026-03-13T03:00:00+03:00'),
      end,
    );
    final samples = [
      sample(bench.id, 2),
      sample(bench.id, 4),
      sample(bench.id, 500),
      sample(bench.id, -1),
    ];
    expect(analyze(samples, period).total.current.sets, 1);
    expect(analyze(samples, period).total.previous!.sets, 1);
    final all = analyze(samples, AthleteMusclePeriod.allTime(end));
    expect(all.total.current.sets, 3);
    expect(all.total.previous, isNull);
    expect(() => AthleteMusclePeriod.custom(end, end), throwsArgumentError);
  });
}
