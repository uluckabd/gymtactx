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

  GymConditions copyWith({
    double? temperature,
    double? humidity,
    GymAirQuality? airQuality,
    double? co2Ppm,
    bool? isVentilationActive,
    DateTime? lastCleaningAt,
    DateTime? updatedAt,
  }) {
    return GymConditions(
      gymId: gymId,
      temperature: temperature ?? this.temperature,
      humidity: humidity ?? this.humidity,
      airQuality: airQuality ?? this.airQuality,
      co2Ppm: co2Ppm ?? this.co2Ppm,
      isVentilationActive: isVentilationActive ?? this.isVentilationActive,
      lastCleaningAt: lastCleaningAt ?? this.lastCleaningAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
