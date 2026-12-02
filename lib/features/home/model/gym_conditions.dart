enum GymAirQuality { good, moderate, poor, unknown }

class GymConditions {
  const GymConditions({
    required this.gymId,
    required this.updatedAt,
    this.temperature,
    this.humidity,
    this.airQuality = GymAirQuality.unknown,
    this.co2Ppm,
    this.isVentilationActive,
    this.lastCleaningAt,
  });

  final String gymId;

  final double? temperature;
  final double? humidity;

  final GymAirQuality airQuality;

  // Gelecekteki sensör entegrasyonu
  final double? co2Ppm;

  final bool? isVentilationActive;

  final DateTime? lastCleaningAt;

  final DateTime updatedAt;

  Duration? get timeSinceCleaning {
    final DateTime? cleaningDate = lastCleaningAt;

    if (cleaningDate == null) return null;

    final Duration difference = DateTime.now().difference(cleaningDate);

    return difference.isNegative ? Duration.zero : difference;
  }
}
