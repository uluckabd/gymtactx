import '../../../product/language/app_strings.dart';

enum GymOccupancyLevel { low, medium, high }

extension GymOccupancyLevelExtension on GymOccupancyLevel {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case GymOccupancyLevel.low:
        return strings.lowOccupancy;

      case GymOccupancyLevel.medium:
        return strings.mediumOccupancy;

      case GymOccupancyLevel.high:
        return strings.highOccupancy;
    }
  }

  static GymOccupancyLevel fromRatio(double ratio) {
    if (ratio >= 0.75) {
      return GymOccupancyLevel.high;
    }

    if (ratio >= 0.45) {
      return GymOccupancyLevel.medium;
    }

    return GymOccupancyLevel.low;
  }
}

class GymOccupancy {
  const GymOccupancy({
    required this.gymId,
    required this.gymName,
    required this.currentPeople,
    required this.capacity,
    required this.isOpen,
    required this.updatedAt,
    this.isEstimated = false,
  });

  final String gymId;
  final String gymName;

  final int currentPeople;
  final int capacity;

  final bool isOpen;
  final bool isEstimated;

  final DateTime updatedAt;

  double get occupancyRatio {
    if (capacity <= 0) return 0;

    return currentPeople / capacity;
  }

  double get progressValue => occupancyRatio.clamp(0.0, 1.0).toDouble();

  int get occupancyPercentage => (occupancyRatio * 100).round();

  int get availableCapacity {
    final int remaining = capacity - currentPeople;

    return remaining > 0 ? remaining : 0;
  }

  GymOccupancyLevel get level =>
      GymOccupancyLevelExtension.fromRatio(occupancyRatio);
}
