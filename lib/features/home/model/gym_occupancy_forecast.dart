import 'gym_occupancy.dart';

class GymOccupancyForecast {
  const GymOccupancyForecast({
    required this.gymId,
    required this.weekday,
    required this.hourlyForecasts,
    required this.generatedAt,
    this.suggestion,
  });

  final String gymId;

  // Pazartesi = 1, Pazar = 7
  final int weekday;

  final List<HourlyOccupancyForecast> hourlyForecasts;

  final DateTime generatedAt;

  final String? suggestion;

  HourlyOccupancyForecast? get quietestHour {
    if (hourlyForecasts.isEmpty) return null;

    return hourlyForecasts.reduce((current, next) {
      return current.occupancyPercentage <= next.occupancyPercentage
          ? current
          : next;
    });
  }
}

class HourlyOccupancyForecast {
  const HourlyOccupancyForecast({
    required this.hour,
    required this.occupancyPercentage,
    this.expectedPeople,
  });

  final int hour;

  final double occupancyPercentage;

  final int? expectedPeople;

  double get occupancyRatio => occupancyPercentage / 100;

  GymOccupancyLevel get level =>
      GymOccupancyLevelExtension.fromRatio(occupancyRatio);

  String get formattedHour => '${hour.toString().padLeft(2, '0')}:00';
}
