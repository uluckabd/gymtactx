import '../../../product/language/app_strings.dart';

enum StatisticsPeriod { weekly, monthly, yearly, allTime }

extension StatisticsPeriodExtension on StatisticsPeriod {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case StatisticsPeriod.weekly:
        return strings.weekly;

      case StatisticsPeriod.monthly:
        return strings.monthly;

      case StatisticsPeriod.yearly:
        return strings.yearly;

      case StatisticsPeriod.allTime:
        return strings.allTime;
    }
  }
}
