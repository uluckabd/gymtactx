import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_set_sample.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_strength_analyzer.dart';

void main() {
  const analyzer = AthleteStrengthAnalyzer();

  AthleteSetSample sample({
    double weight = 80,
    int reps = 8,
    String sessionId = 'session_1',
    String exerciseId = 'bench_press',
    int day = 1,
  }) {
    return AthleteSetSample(
      sessionId: sessionId,
      exerciseId: exerciseId,
      performedAt: DateTime(2026, 12, day),
      weightKg: weight,
      repetitions: reps,
    );
  }

  test('Tahmini maksimum kuvvet doğru hesaplanır', () {
    expect(analyzer.estimateOneRepMax(sample()), closeTo(101.33, 0.01));
  });

  test('Tek tekrarda kayıtlı ağırlık kullanılır', () {
    expect(analyzer.estimateOneRepMax(sample(reps: 1)), 80);
  });

  test('Geçersiz veriler tahmin üretmez', () {
    expect(analyzer.estimateOneRepMax(sample(weight: -10)), isNull);

    expect(analyzer.estimateOneRepMax(sample(reps: 0)), isNull);

    expect(analyzer.estimateOneRepMax(sample(reps: 20)), isNull);
  });

  test('Her antrenmanın en iyi seti seçilir', () {
    final result = analyzer.analyzeExercise(
      exerciseId: 'bench_press',
      samples: [
        sample(weight: 60),
        sample(weight: 80),
        sample(weight: 85, sessionId: 'session_2', day: 2),
        sample(weight: 120, exerciseId: 'squat'),
      ],
    );

    expect(result.length, 2);

    expect(result.first.estimatedOneRepMaxKg, closeTo(101.33, 0.01));

    expect(result.last.estimatedOneRepMaxKg, closeTo(107.67, 0.01));
  });
}
