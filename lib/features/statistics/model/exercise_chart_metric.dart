import '../../../product/language/app_strings.dart';

enum ExerciseChartMetric { weight, volume, repetitions, oneRepMax }

extension ExerciseChartMetricExtension on ExerciseChartMetric {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case ExerciseChartMetric.weight:
        return strings.weight;

      case ExerciseChartMetric.volume:
        return strings.workoutVolume;

      case ExerciseChartMetric.repetitions:
        return strings.repetition;

      case ExerciseChartMetric.oneRepMax:
        return strings.oneRepMax;
    }
  }

  String get unit {
    const strings = AppStrings();

    switch (this) {
      case ExerciseChartMetric.weight:
      case ExerciseChartMetric.volume:
      case ExerciseChartMetric.oneRepMax:
        return strings.kilogram;

      case ExerciseChartMetric.repetitions:
        return strings.repetition;
    }
  }
}
