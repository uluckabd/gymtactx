import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/data/athlete_local_history_source.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_analysis_service.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/workout/model/workout_exercise.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/model/workout_set.dart';

void main() {
  final reference = DateTime.utc(2026, 6, 1, 12);
  const bench = ExerciseCatalog.benchPress;
  WorkoutSession workout(int i) => WorkoutSession.snapshot(
    WorkoutSession(
        id: 'w$i',
        title: 'Benchmark',
        type: WorkoutSessionType.free,
        status: WorkoutSessionStatus.completed,
        exercises: [
          WorkoutExercise(
            exercise: bench,
            recommendedSetCount: 3,
            recommendedRepetitions: 5,
            recommendedWeight: 80,
            sets: [
              for (var set = 0; set < 3; set++)
                WorkoutSet(
                  weight: 80.0 + i % 4 + set,
                  repetitions: 5,
                  isCompleted: true,
                ),
            ],
          ),
        ],
      )
      ..finishedAt = reference.subtract(Duration(days: i))
      ..elapsedDuration = const Duration(minutes: 45),
  );

  for (final size in [100, 1000, 10000]) {
    test('Synthetic same-snapshot assessment and forecast $size', () async {
      final data = List.generate(size, workout, growable: false);
      var reads = 0;
      final service = AthleteAnalysisService(
        memberId: 'synthetic',
        gymId: 'test',
        isCurrent: () => true,
        catalog: ExerciseCatalog.shared,
        source: AthleteLocalHistorySource(
          memberId: 'synthetic',
          gymId: 'test',
          revision: () => 1,
          readHistory: () {
            reads++;
            return data;
          },
        ),
      );
      final assessment = <int>[], forecast = <int>[];
      for (var i = 0; i < 4; i++) {
        service.invalidateHistory();
        final watch = Stopwatch()..start();
        final report = await service.analyzeAssessment(reference: reference);
        watch.stop();
        if (i > 0) assessment.add(watch.elapsedMicroseconds);
        expect(report.training.total.sessions, size);
        expect(report.training.total.sets, 3 * size);
        expect(report.strength[bench.id]!.sessionCount, size);
        expect(report.muscles.total.current.sets, 84);
        watch
          ..reset()
          ..start();
        final result = await service.analyzeForecast(
          exerciseId: bench.id,
          reference: reference,
          horizon: const Duration(days: 30),
        );
        watch.stop();
        if (i > 0) forecast.add(watch.elapsedMicroseconds);
        expect(result.forecast.projection!.expectedKg.isFinite, isTrue);
        expect(reads, i + 1);
      }
      assessment.sort();
      forecast.sort();
      // Only aggregate synthetic timings. No athlete observations.
      // ignore: avoid_print
      print(
        'BENCH sessions=$size assessment_us=${assessment[1]} forecast_us=${forecast[1]}',
      );
    });
  }
}
