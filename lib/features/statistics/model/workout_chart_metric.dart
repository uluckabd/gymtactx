import '../../../product/language/app_strings.dart';

enum WorkoutChartMetric { volume, sets, repetitions, duration }

extension WorkoutChartMetricExtension on WorkoutChartMetric {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case WorkoutChartMetric.volume:
        return strings.workoutVolume;

      case WorkoutChartMetric.sets:
        return strings.set;

      case WorkoutChartMetric.repetitions:
        return strings.repetition;

      case WorkoutChartMetric.duration:
        return strings.duration;
    }
  }

  String get unit {
    const strings = AppStrings();

    switch (this) {
      case WorkoutChartMetric.volume:
        return strings.kilogram;

      case WorkoutChartMetric.sets:
        return strings.set;

      case WorkoutChartMetric.repetitions:
        return strings.repetition;

      case WorkoutChartMetric.duration:
        return strings.minute;
    }
  }
}
