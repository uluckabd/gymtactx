import 'gym_occupancy.dart';

class LiveEquipmentUsage {
  const LiveEquipmentUsage({
    required this.equipmentId,
    required this.equipmentName,
    required this.totalCount,
    required this.occupiedCount,
    required this.updatedAt,
    this.unavailableCount = 0,
    this.isEstimated = false,
    this.imagePath,
  });

  final String equipmentId;
  final String equipmentName;

  final int totalCount;
  final int occupiedCount;

  // Arızalı veya bakımda olan ekipmanlar
  final int unavailableCount;

  final DateTime updatedAt;

  final bool isEstimated;

  final String? imagePath;

  int get operationalCount {
    final int count = totalCount - unavailableCount;

    return count > 0 ? count : 0;
  }

  int get availableCount {
    final int count = operationalCount - occupiedCount;

    return count > 0 ? count : 0;
  }

  double get occupancyRatio {
    if (operationalCount <= 0) return 0;

    return occupiedCount / operationalCount;
  }

  double get progressValue => occupancyRatio.clamp(0.0, 1.0).toDouble();

  int get occupancyPercentage => (occupancyRatio * 100).round();

  bool get isFullyOccupied =>
      operationalCount > 0 && occupiedCount >= operationalCount;

  bool get isUnavailable => operationalCount == 0;

  GymOccupancyLevel get level =>
      GymOccupancyLevelExtension.fromRatio(occupancyRatio);
}
