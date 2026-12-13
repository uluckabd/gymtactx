import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_plateau_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_set_sample.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_strength_forecast.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_wellness.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_goal_analyzer.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_performance_forecaster.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_plateau_analyzer.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_scenario_engine.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_training_response_analyzer.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';

void main() {
  const bench = ExerciseCatalog.benchPress;
  final origin = DateTime.utc(2026, 1, 1);
  final detector = AthletePlateauAnalyzer();
  const engine = AthletePerformanceForecaster();
  AthleteSetSample sample(int day, double kg) => AthleteSetSample(
    sessionId: 's$day',
    exerciseId: bench.id,
    performedAt: origin.add(Duration(days: day)),
    weightKg: kg,
    repetitions: 1,
  );
  List<AthleteSetSample> series(int n, {double slope = 1}) => [
    for (var i = 0; i < n; i++) sample(i * 7, 100 + i * slope),
  ];
  AthleteStrengthForecast predict(
    List<AthleteSetSample> data, {
    int days = 7,
    DateTime? reference,
    ForecastPolicy? policy,
  }) {
    final history = detector.analyze(exercise: bench, samples: data);
    return engine.forecast((
      history: history,
      reference: reference ?? history.end ?? origin,
      horizon: Duration(days: days),
      adherencePercent: null,
      policy: policy ?? ForecastPolicy(),
    ));
  }

  test(
    'Long forecasts require distinct observation days as well as elapsed history',
    () {
      final sparse = [
        for (var i = 0; i < 6; i++) sample(i * 20, 80 + i.toDouble()),
      ];
      expect(
        predict(sparse, days: 90).limits,
        contains(ForecastLimit.sparseDates),
      );
      expect(predict(series(14), days: 90).projection, isNotNull);
    },
  );

  test(
    'Uncertainty reflects residual variation and growth cannot exceed the configured cap',
    () {
      final noisy = predict([
        for (var i = 0; i < 12; i++)
          sample(i * 7, 100.0 + i + (i.isOdd ? 5 : -5)),
      ]);
      expect(noisy.projection!.residualKg, greaterThan(4));
      final capped = predict(
        series(12, slope: 10),
        days: 30,
        policy: ForecastPolicy(maxChangeFraction: 0.01),
      );
      expect(capped.projection!.changePercent, closeTo(1, 1e-8));
    },
  );

  test(
    'Linear growth and decline, elapsed dates, horizon damping and limits',
    () {
      final data = series(18, slope: 3);
      final short = predict(data);
      final long = predict(data, days: 90);
      expect(short.projection!.dailySlopeKg, closeTo(3 / 7, 1e-9));
      expect(short.projection!.changeKg, inInclusiveRange(0, 3));
      expect(long.projection!.changeKg, lessThan(3 * 90 / 7));
      expect(
        long.projection!.upperKg - long.projection!.lowerKg,
        greaterThan(short.projection!.upperKg - short.projection!.lowerKg),
      );
      expect(predict(series(10, slope: -2)).projection!.changeKg, lessThan(0));
      for (final horizon in ForecastHorizon.values) {
        final f = predict(data, days: horizon.days);
        expect(f.target.difference(f.start).inDays, horizon.days);
        expect(f.projection, isNotNull);
      }
      expect(predict(data, days: 11).projection, isNotNull);
      expect(predict(data, days: 91).projection, isNull);
      expect(predict(data, days: 0).projection, isNull);
      expect(
        predict(data, days: 30, policy: ForecastPolicy(maxDays: 20)).projection,
        isNull,
      );
    },
  );

  test('Irregular intervals use dates, not workout positions', () {
    final result = predict([
      for (final d in [0, 1, 9, 23, 25, 39, 41, 60]) sample(d, 80 + d * 0.5),
    ]);
    expect(result.projection!.longSlopeKg, closeTo(0.5, 1e-9));
    expect(result.projection!.recentSlopeKg, closeTo(0.5, 1e-9));
    expect(result.projection!.residualKg, closeTo(0, 1e-5));
  });

  test('Plateau stays flat with an explicitly uncalibrated band', () {
    final f = predict(series(10, slope: 0));
    expect(f.input.history.status, PlateauStatus.possiblePlateau);
    expect(f.projection!.expectedKg, 100);
    expect(f.projection!.upperKg, greaterThan(100));
    expect(f.projection!.lowerKg, lessThan(100));
    expect(f.limits, contains(ForecastLimit.uncalibratedRange));
    expect(() => f.limits.clear(), throwsUnsupportedError);
  });

  test(
    'Sparse, stale, invalid or empty history cannot support a projection',
    () {
      for (final f in [
        predict([]),
        predict(series(5)),
        predict(series(6), days: 60),
        predict(series(8), reference: origin.add(const Duration(days: 100))),
        predict([
          sample(0, double.nan),
          sample(1, double.infinity),
          sample(2, -1),
        ]),
        predict([for (var i = 0; i < 6; i++) sample(i, 80)]),
      ]) {
        expect(f.projection, isNull);
        expect(f.level, ForecastLevel.insufficient);
      }
      expect(
        () => ForecastPolicy(maxChangeFraction: double.nan),
        throwsArgumentError,
      );
    },
  );

  test('Goals use the bounded curve and require supported positive trends', () {
    const goals = AthleteGoalAnalyzer();
    final up = predict(series(12, slope: 2), days: 30);
    final target = goals.analyze(up, 125, deadline: up.target);
    expect(target.remainingKg, 3);
    expect(target.status, GoalStatus.projected);
    expect(target.evaluation, GoalDeadline.within);
    expect(target.estimatedTime!.inDays, 12);
    expect(
      goals.analyze(up, 125, deadline: up.start).evaluation,
      GoalDeadline.after,
    );
    expect(goals.analyze(up, 120).status, GoalStatus.achieved);
    for (final invalid in [0.0, -5.0, double.nan, double.infinity]) {
      expect(goals.analyze(up, invalid).status, GoalStatus.invalid);
    }
    for (final f in [
      up,
      predict(series(8, slope: 0)),
      predict(series(8, slope: -2)),
      predict([]),
    ]) {
      expect(goals.analyze(f, 200).projectedDate, isNull);
    }
  });

  test('Workload scenarios adjust only arithmetic outputs', () {
    final forecast = predict(series(12), days: 14);
    final comparison = const AthleteScenarioEngine().compare(
      forecast: forecast,
      initial: (
        weeklySessions: 2.0,
        kgPerSession: 500.0,
        adherencePercent: 80.0,
      ),
      response: TrainingResponse([], {}),
      scenarios: [
        AthleteScenario(id: 'more', frequencyFactor: 1.5),
        AthleteScenario(id: 'less', frequencyFactor: 0.5),
        AthleteScenario(id: 'volume', volumePerSessionFactor: 1.2),
        AthleteScenario(id: 'lighter', volumePerSessionFactor: 0.8),
        AthleteScenario(id: 'attendance', adherencePercent: 100),
        AthleteScenario(id: 'pause', pause: const Duration(days: 7)),
        AthleteScenario(
          id: 'custom',
          frequencyFactor: 2,
          volumePerSessionFactor: 0.5,
        ),
      ],
    );
    expect(comparison.baseline.sessions, 4);
    expect(comparison.baseline.strength, same(forecast));
    final options = comparison.alternatives;
    expect(options['more']!.sessions, 6);
    expect(options['less']!.weeklyDelta, -1);
    expect(options['volume']!.volumeDeltaKg, 400);
    expect(options['lighter']!.volumeKg, 1600);
    expect(options['attendance']!.sessions, 5);
    expect(options['pause']!.sessions, 2);
    expect(options['custom']!.volumeKg, 2000);
    expect(options.values.every((v) => v.strength == null), isTrue);
    expect(comparison.directlyComparable, isFalse);
    expect(() => options.clear(), throwsUnsupportedError);
    expect(
      () => AthleteScenario(id: 'x', frequencyFactor: double.infinity),
      throwsArgumentError,
    );
  });

  test('Only variable factors with enough paired windows get associations', () {
    final data = [
      sample(0, 100),
      for (var i = 0; i < 5; i++) ...[
        sample(i * 14 + 1, 100),
        sample(i * 14 + 8 + i, 101 + i.toDouble()),
        if (i.isOdd) sample(i * 14 + 5, 100),
      ],
    ];
    final ref = origin.add(const Duration(days: 70));
    final f = predict(data, reference: ref);
    final response = const AthleteTrainingResponseAnalyzer().analyze(
      input: f.input,
      samples: data,
      adherenceByWindow: {for (var i = 0; i < 5; i++) i: 80 + i.toDouble()},
      reports: [
        for (var i = 0; i < 5; i++)
          AthleteWellness(
            memberId: 'm',
            recordedAt: origin.add(Duration(days: i * 14 + 4)),
            fatigue: i.toDouble(),
          ),
      ],
    );
    expect(response.windows.length, 5);
    expect(response.associations.keys, containsAll(ResponseFactor.values));
    expect(
      response.associations[ResponseFactor.reportedFatigue]!.correlation,
      closeTo(1, 1e-9),
    );
    expect(
      response.associations[ResponseFactor.attendancePercent]!.correlation,
      closeTo(-1, 1e-9),
    );
    expect(
      const AthleteTrainingResponseAnalyzer()
          .analyze(input: predict(series(7)).input, samples: series(7))
          .associations,
      isEmpty,
    );
  });

  test(
    'Expanding validation excludes held-out values, computes MAE and MAPE',
    () async {
      Future<ForecastValidation> validate(List<AthleteSetSample> data) =>
          AthleteForecastValidator(engine, detector).validate(
            exercise: bench,
            samples: data,
            history: predict(data).input.history,
            policy: ForecastPolicy(),
          );
      final a = await validate(series(10, slope: 0));
      expect(a.trials.length, 4);
      expect(a.maeKg, 0);
      expect(a.mape, 0);
      expect(a.lastValueMaeKg, 0);
      expect(a.lastValueMape, 0);
      final b = await validate([...series(9, slope: 0), sample(63, 125)]);
      expect(b.trials.last.expectedKg, a.trials.last.expectedKg);
      expect(b.maeKg, closeTo(6.25, 1e-9));
      expect(b.mape, closeTo(5, 1e-9));
      expect(b.lastValueMaeKg, closeTo(6.25, 1e-9));
      expect(b.lastValueMape, closeTo(5, 1e-9));
      final rising = await validate(series(10, slope: 2));
      expect(rising.lastValueMaeKg, 2);
      expect(rising.maeKg!, lessThan(rising.lastValueMaeKg!));
      expect(rising.mape!, lessThan(rising.lastValueMape!));
      expect((await validate(series(7))).lastValueMaeKg, isNull);
      expect((await validate(series(7))).maeKg, isNull);
    },
  );
}
