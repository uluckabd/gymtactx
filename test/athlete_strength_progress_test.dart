import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_strength_point.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_strength_progress.dart';

void main() {
  AthleteStrengthPoint point(int day, double kg, [String id = 'a']) =>
      AthleteStrengthPoint(
        sessionId: 's$day',
        exerciseId: id,
        recordedAt: DateTime.utc(2026, 1, 1 + day),
        estimatedOneRepMaxKg: kg,
      );

  AthleteStrengthProgress progress(List<double> values) =>
      AthleteStrengthProgress(
        exerciseId: 'a',
        points: values.asMap().entries.map((e) => point(e.key, e.value)),
      );

  test('Chronological session maxima, total and fractional-week change', () {
    final points = [
      point(10, 110),
      point(0, 100),
      point(5, 120),
      point(5, 115),
      point(10, 300, 'b'),
    ];
    final result = AthleteStrengthProgress(exerciseId: 'a', points: points);
    points.clear();
    expect(result.sessionCount, 3);
    expect(result.initialStrengthKg, 100);
    expect(result.currentStrengthKg, 110);
    expect(result.bestStrengthKg, 120);
    expect(result.changeKg, 10);
    expect(result.changePercentage, 10);
    expect(result.weeklyChangeKg, closeTo(7, 1e-9));
    expect(() => result.points.clear(), throwsUnsupportedError);
  });

  test('Empty history has no comparison or trend', () {
    final empty = progress([]);
    expect(empty.hasData, isFalse);
    expect(empty.changeKg, isNull);
    expect(empty.changePercentage, isNull);
    expect(empty.weeklyChangeKg, isNull);
    expect(empty.trend, AthletePerformanceTrend.insufficientData);
  });

  test('Decimal weights respect both inclusive trend thresholds', () {
    AthletePerformanceTrend trend(double kg) =>
        progress([80, 80, 80, kg, kg, kg]).trend;
    expect(trend(81.6), AthletePerformanceTrend.rising);
    expect(trend(78.4), AthletePerformanceTrend.falling);
    expect(trend(81.599), AthletePerformanceTrend.stable);
    expect(trend(78.401), AthletePerformanceTrend.stable);
  });

  test('Empty, invalid and insufficient data', () {
    final empty = progress([double.nan, double.infinity, -1, 0]);
    expect(empty.sessionCount, 0);
    expect(empty.initialStrengthKg, isNull);
    expect(empty.currentStrengthKg, isNull);
    expect(empty.bestStrengthKg, isNull);
    final single = progress([85]);
    expect(single.currentStrengthKg, 85);
    expect(single.changeKg, isNull);
    expect(single.changePercentage, isNull);
    final short = progress([100, 101, 102, 103, 104]);
    expect(short.weeklyChangeKg, isNull);
    expect(short.recentChangeKg, isNull);
    expect(short.recentChangePercentage, isNull);
    expect(short.trend, AthletePerformanceTrend.insufficientData);
    expect(
      progress([double.minPositive, double.maxFinite]).changePercentage,
      isNull,
    );
  });

  test(
    'Only last two windows count, inclusive thresholds and isolated spikes',
    () {
      final up = progress([200, 99, 100, 101, 103, 101, 102]);
      expect(up.recentChangeKg, 2);
      expect(up.recentChangePercentage, 2);
      expect(up.trend, AthletePerformanceTrend.rising);
      final down = progress([100, 100, 100, 98, 98, 98, 98, 93]);
      expect(down.weeklyChangeKg, -7);
      expect(down.changePercentage, closeTo(-7, 1e-9));
      expect(
        progress([100, 100, 100, 98, 98, 93]).trend,
        AthletePerformanceTrend.falling,
      );
      expect(
        progress([100, 100, 100, 100, 101, 180]).trend,
        AthletePerformanceTrend.stable,
      );
    },
  );
}
