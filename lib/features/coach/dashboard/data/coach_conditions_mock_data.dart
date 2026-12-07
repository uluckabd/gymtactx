import 'package:gymtactx/features/home/model/gym_conditions.dart';

class CoachConditionsMockData {
  const CoachConditionsMockData._();

  static GymConditions getConditions(String gymId) {
    final now = DateTime.now();

    return GymConditions(
      gymId: gymId,
      temperature: 24,
      humidity: 45,
      airQuality: GymAirQuality.good,
      isVentilationActive: true,
      lastCleaningAt: now.subtract(const Duration(hours: 2)),
      updatedAt: now,
    );
  }
}
