import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_plateau_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_set_sample.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_plateau_analyzer.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';

void main() {
  const bench = ExerciseCatalog.benchPress;
  AthleteSetSample sample(
    int i,
    double kg, {
    int reps = 1,
    int? day,
    String? id,
  }) => AthleteSetSample(
    sessionId: 's$i',
    exerciseId: id ?? bench.id,
    performedAt: DateTime.utc(2026, 1, 1 + (day ?? i * 7)),
    weightKg: kg,
    repetitions: reps,
  );
  AthletePlateauAnalysis analyze(
    List<double> kg, {
    PlateauPolicy? policy,
    List<int>? days,
    List<int>? reps,
  }) => AthletePlateauAnalyzer(policy: policy).analyze(
    exercise: bench,
    samples: [
      for (var i = 0; i < kg.length; i++)
        sample(i, kg[i], day: days?[i], reps: reps?[i] ?? 1),
    ],
  );

  test('Regular gains and sustained losses', () {
    final up = analyze([80, 82, 84, 86, 88, 90]);
    expect(up.status, PlateauStatus.improving);
    expect(up.lastMeaningfulGain, up.end);
    expect(up.sessionsWithoutGain, 0);
    final down = analyze([100, 98, 96, 94, 92, 90]);
    expect(down.status, PlateauStatus.declining);
    expect(down.changeKg, -6);
    expect(down.reasons, contains(PlateauReason.sustainedDecline));
  });

  test('Five sessions over exactly three weeks qualify', () {
    final report = analyze([100, 100, 100, 100, 100], days: [0, 5, 10, 15, 21]);
    expect(report.status, PlateauStatus.possiblePlateau);
    expect(report.level, PlateauDataLevel.limited);
    expect(report.possiblePlateauDuration, const Duration(days: 21));
    expect(report.lastMeaningfulGain, isNull);
    expect(report.sessionsWithoutGain, 4);
    expect(report.reasons, contains(PlateauReason.repeatedPerformance));
    expect(() => report.observations.clear(), throwsUnsupportedError);
    expect(() => report.reasons.clear(), throwsUnsupportedError);
  });

  test(
    'Stable after a recent gain, plateau after sustained repetition, then recovery',
    () {
      expect(
        analyze([100, 100, 105, 105, 105, 105]).status,
        PlateauStatus.stable,
      );
      final flat = [100.0, 100.0, 105.0, 105.0, 105.0, 105.0, 105.0, 105.0];
      expect(analyze(flat).status, PlateauStatus.possiblePlateau);
      expect(analyze([...flat, 110]).status, PlateauStatus.improving);
    },
  );

  test('Single dip is not a plateau or sustained loss', () {
    for (final count in [5, 6, 9]) {
      final result = analyze([...List<double>.filled(count - 1, 100), 75]);
      expect(result.status, PlateauStatus.stable);
      expect(result.reasons, contains(PlateauReason.isolatedDrop));
    }
  });

  test('More reps at unchanged load count even below a custom threshold', () {
    final report = analyze(
      List.filled(6, 80),
      reps: [5, 5, 5, 5, 5, 6],
      policy: PlateauPolicy(thresholdPercent: 5),
    );
    expect(report.status, PlateauStatus.improving);
    expect(report.reasons, contains(PlateauReason.moreRepsAtSameLoad));
  });

  test('Empty, too few sessions or short span', () {
    expect(analyze([]).currentStrengthKg, isNull);
    expect(analyze([90, 90, 90, 90]).status, PlateauStatus.insufficientData);
    expect(
      analyze([90, 90, 90, 90, 90], days: [0, 5, 10, 15, 20]).status,
      PlateauStatus.insufficientData,
    );
    expect(
      analyze(
        List.filled(6, 90),
        policy: PlateauPolicy(minimumSessions: 7),
      ).status,
      PlateauStatus.insufficientData,
    );
    expect(
      analyze(
        List.filled(6, 90),
        policy: PlateauPolicy(minimumSpan: const Duration(days: 36)),
      ).status,
      PlateauStatus.insufficientData,
    );
  });

  test('Threshold boundary and policy validation', () {
    final rules = PlateauPolicy(thresholdPercent: 3);
    expect(
      analyze([100, 100, 100, 100, 100, 103], policy: rules).status,
      PlateauStatus.improving,
    );
    expect(
      analyze([
        100,
        100,
        100,
        100,
        100,
        102.99,
      ], policy: rules).lastMeaningfulGain,
      isNull,
    );
    expect(
      () => PlateauPolicy(thresholdPercent: double.nan),
      throwsArgumentError,
    );
    expect(() => PlateauPolicy(minimumSessions: 4), throwsArgumentError);
  });

  test('Invalid, duplicate, mixed and unsorted observations', () {
    final result = AthletePlateauAnalyzer().analyze(
      exercise: bench,
      samples: [
        sample(4, 90),
        sample(2, 80),
        sample(2, 75),
        sample(3, double.nan),
        sample(5, double.infinity),
        sample(6, -1),
        sample(7, 0),
        sample(8, 120, reps: 11),
        sample(1, 150, id: ExerciseCatalog.squat.id),
      ],
    );
    expect(result.sessionCount, 2);
    expect(result.observations.first.loadKg, 80);
    expect(result.currentStrengthKg, 90);
    expect(result.start, DateTime.utc(2026, 1, 15));
  });

  test('Long gap and lower training frequency and volume have evidence', () {
    final result = analyze(
      [80, 80, 80, 80, 80, 80],
      days: [0, 3, 6, 9, 30, 35],
    );
    expect(result.longestGap, const Duration(days: 21));
    expect(result.workload!.frequency!.delta, -2);
    expect(result.workload!.volumeKg!.delta, -160);
    expect(
      result.reasons,
      containsAll([
        PlateauReason.longGap,
        PlateauReason.lowerFrequency,
        PlateauReason.lowerVolume,
        PlateauReason.changedRoutine,
      ]),
    );
  });

  test('Slower trend compares adjacent median windows', () {
    final result = analyze([80, 80, 80, 100, 100, 100, 101, 101, 101]);
    expect(result.priorChangePercent, 25);
    expect(result.changePercent, 1);
    expect(result.reasons, contains(PlateauReason.slowerProgress));
  });
}
