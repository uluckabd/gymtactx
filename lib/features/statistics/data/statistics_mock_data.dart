import '../../program/model/exercise.dart';
import '../model/exercise_performance.dart';
import '../model/frequent_exercise.dart';
import '../model/muscle_statistics.dart';
import '../model/personal_record.dart';
import '../model/statistics_period.dart';
import '../model/workout_chart_point.dart';
import '../model/workout_statistics.dart';

class StatisticsMockData {
  const StatisticsMockData();

  // Genel istatistik verileri

  WorkoutStatistics getStatistics(StatisticsPeriod period) {
    switch (period) {
      case StatisticsPeriod.weekly:
        return const WorkoutStatistics(
          workoutCount: 4,
          totalDuration: Duration(hours: 3, minutes: 42),
          totalVolume: 12850,
          completedSetCount: 64,
          totalRepetitions: 692,
          previousPeriodVolume: 11000,
        );

      case StatisticsPeriod.monthly:
        return const WorkoutStatistics(
          workoutCount: 18,
          totalDuration: Duration(hours: 16, minutes: 24),
          totalVolume: 42850,
          completedSetCount: 286,
          totalRepetitions: 3146,
          previousPeriodVolume: 34500,
        );

      case StatisticsPeriod.yearly:
        return const WorkoutStatistics(
          workoutCount: 186,
          totalDuration: Duration(hours: 162),
          totalVolume: 485600,
          completedSetCount: 3240,
          totalRepetitions: 35640,
          previousPeriodVolume: 410000,
        );

      case StatisticsPeriod.allTime:
        return const WorkoutStatistics(
          workoutCount: 240,
          totalDuration: Duration(hours: 210),
          totalVolume: 620400,
          completedSetCount: 4160,
          totalRepetitions: 45760,
        );
    }
  }

  // Antrenman grafik verileri

  List<WorkoutChartPoint> getChartPoints(StatisticsPeriod period) {
    switch (period) {
      case StatisticsPeriod.weekly:
        return _createChartPoints(
          period,
          labels: ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'],
          volumes: [3200, 0, 2800, 0, 3850, 0, 3000],
        );

      case StatisticsPeriod.monthly:
        return _createChartPoints(
          period,
          labels: ['1. Hft', '2. Hft', '3. Hft', '4. Hft'],
          volumes: [8200, 10400, 11250, 13000],
        );

      case StatisticsPeriod.yearly:
        return _createChartPoints(
          period,
          labels: ['O', 'Ş', 'M', 'N', 'M', 'H', 'T', 'A', 'E', 'E', 'K', 'A'],
          volumes: [
            32000,
            34000,
            29500,
            36500,
            39000,
            42000,
            40500,
            43000,
            45000,
            45000,
            48000,
            51100,
          ],
        );

      case StatisticsPeriod.allTime:
        return _createChartPoints(
          period,
          labels: ['2025', '2026'],
          volumes: [134800, 485600],
        );
    }
  }

  List<WorkoutChartPoint> _createChartPoints(
    StatisticsPeriod period, {
    required List<String> labels,
    required List<double> volumes,
  }) {
    final statistics = getStatistics(period);

    final total = volumes.fold<double>(0.0, (sum, volume) => sum + volume);

    int allocatedSets = 0;
    int allocatedRepetitions = 0;
    int allocatedMinutes = 0;

    double allocatedVolume = 0.0;
    double cumulativeRatio = 0.0;

    return List.generate(labels.length, (index) {
      final ratio = total > 0 ? volumes[index] / total : 0.0;

      cumulativeRatio += ratio;

      final isLast = index == labels.length - 1;

      final targetRatio = isLast && total > 0 ? 1.0 : cumulativeRatio;

      final targetSets = (statistics.completedSetCount * targetRatio).round();

      final targetRepetitions = (statistics.totalRepetitions * targetRatio)
          .round();

      final targetMinutes = (statistics.totalDuration.inMinutes * targetRatio)
          .round();

      final targetVolume = statistics.totalVolume * targetRatio;

      final point = WorkoutChartPoint(
        label: labels[index],
        volume: targetVolume - allocatedVolume,
        completedSets: targetSets - allocatedSets,
        repetitions: targetRepetitions - allocatedRepetitions,
        durationMinutes: targetMinutes - allocatedMinutes,
      );

      allocatedSets = targetSets;
      allocatedRepetitions = targetRepetitions;
      allocatedMinutes = targetMinutes;
      allocatedVolume = targetVolume;

      return point;
    });
  }

  // Kas grubu dağılımı

  List<MuscleStatistics> getMuscleStatistics(StatisticsPeriod period) {
    final statistics = getStatistics(period);

    final totalSets = statistics.completedSetCount;
    final totalVolume = statistics.totalVolume;

    final distribution = <MuscleGroup, int>{
      MuscleGroup.back: 18,
      MuscleGroup.chest: 12,
      MuscleGroup.leg: 10,
      MuscleGroup.biceps: 8,
      MuscleGroup.triceps: 7,
      MuscleGroup.shoulder: 5,
      MuscleGroup.forearm: 4,
    };

    int remainingSets = totalSets;

    return distribution.entries.map((entry) {
      final ratio = entry.value / 64;

      final setCount = entry.key == distribution.keys.last
          ? remainingSets
          : (totalSets * ratio).floor();

      remainingSets -= setCount;

      return MuscleStatistics(
        muscleGroup: entry.key,
        completedSetCount: setCount,
        totalVolume: totalVolume * ratio,
      );
    }).toList();
  }

  // Örnek hareket listesi

  List<Exercise> get exercises => const [
    Exercise(
      name: 'Bench Press',
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.chest,
    ),
    Exercise(
      name: 'Squat',
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.leg,
    ),
    Exercise(
      name: 'Deadlift',
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.back,
    ),
    Exercise(
      name: 'Lat Pulldown',
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.back,
    ),
    Exercise(
      name: 'Barbell Curl',
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.biceps,
    ),
    Exercise(
      name: 'Shoulder Press',
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.shoulder,
    ),
  ];

  // En sık yapılan hareketler

  List<FrequentExercise> getFrequentExercises(StatisticsPeriod period) {
    final statistics = getStatistics(period);
    final workoutCount = statistics.workoutCount;

    final frequencies = <String, double>{
      'Lat Pulldown': 1.0,
      'Bench Press': 0.75,
      'Barbell Curl': 0.75,
      'Squat': 0.50,
      'Deadlift': 0.25,
      'Shoulder Press': 0.25,
    };

    final result = exercises
        .map((exercise) {
          final frequency = frequencies[exercise.name] ?? 0.0;

          return FrequentExercise(
            exercise: exercise,
            workoutCount: (workoutCount * frequency).round(),
          );
        })
        .where((item) {
          return item.workoutCount > 0;
        })
        .toList();

    result.sort((first, second) {
      return second.workoutCount.compareTo(first.workoutCount);
    });

    return result.take(3).toList();
  }

  // Hareket performans verileri

  List<ExercisePerformance> getExercisePerformance(Exercise exercise) {
    final weights = _getExerciseWeights(exercise.name);
    final now = DateTime.now();

    return List.generate(weights.length, (index) {
      final weight = weights[index];

      return ExercisePerformance(
        exercise: exercise,
        date: DateTime(now.year, now.month - (weights.length - 1 - index), 1),
        maximumWeight: weight,
        totalVolume: weight * 24,
        totalRepetitions: 24,
        completedSetCount: 3,
        bestSetWeight: weight,
        bestSetRepetitions: 8,
      );
    });
  }

  List<double> _getExerciseWeights(String exerciseName) {
    switch (exerciseName) {
      case 'Bench Press':
        return [60, 65, 65, 70, 75, 80];

      case 'Squat':
        return [70, 75, 80, 85, 90, 100];

      case 'Deadlift':
        return [80, 90, 95, 100, 110, 120];

      case 'Lat Pulldown':
        return [35, 40, 40, 45, 50, 55];

      case 'Barbell Curl':
        return [20, 25, 25, 30, 30, 35];

      case 'Shoulder Press':
        return [20, 25, 30, 30, 35, 40];

      default:
        return [];
    }
  }

  // Kişisel rekorlar

  List<PersonalRecord> get personalRecords {
    final records = <PersonalRecord>[];

    for (final exercise in exercises) {
      final performances = getExercisePerformance(exercise);

      if (performances.isEmpty) {
        continue;
      }

      double? currentWeight;
      double? previousWeight;

      ExercisePerformance? bestPerformance;

      for (final performance in performances) {
        if (currentWeight == null ||
            performance.maximumWeight > currentWeight) {
          previousWeight = currentWeight;
          currentWeight = performance.maximumWeight;
          bestPerformance = performance;
        }
      }

      if (bestPerformance == null || currentWeight == null) {
        continue;
      }

      records.add(
        PersonalRecord(
          exercise: exercise,
          recordDate: bestPerformance.date,
          currentWeight: currentWeight,
          previousWeight: previousWeight,
          repetitions: bestPerformance.bestSetRepetitions,
        ),
      );
    }

    return records;
  }
}
