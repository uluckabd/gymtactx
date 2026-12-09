import 'package:gymtactx/features/coach/dashboard/model/coach_machine_forecast.dart';
import 'package:gymtactx/features/home/model/gym_occupancy_forecast.dart';
import 'package:gymtactx/features/home/model/live_equipment_usage.dart';

class CoachMachineForecastMockData {
  const CoachMachineForecastMockData();

  List<CoachMachineForecast> getForecasts({
    required List<LiveEquipmentUsage> equipment,
    required List<GymOccupancyForecast> gymForecasts,
  }) {
    return List.unmodifiable(
      equipment
          .where((machine) => machine.operationalCount > 0)
          .map((machine) => _createMachineForecast(machine, gymForecasts)),
    );
  }

  CoachMachineForecast _createMachineForecast(
    LiveEquipmentUsage machine,
    List<GymOccupancyForecast> gymForecasts,
  ) {
    final offset = _getMachineOffset(machine.equipmentId);

    final weeklyForecasts = <int, Map<String, double>>{};

    for (final forecast in gymForecasts) {
      final hourlyForecasts = <String, double>{};

      for (final hour in forecast.hourlyForecasts) {
        final percentage = (hour.occupancyPercentage + offset)
            .clamp(0.0, 100.0)
            .toDouble();

        hourlyForecasts[hour.formattedHour] = percentage;
      }

      weeklyForecasts[forecast.weekday] = hourlyForecasts;
    }

    return CoachMachineForecast(
      machineId: machine.equipmentId,
      machineName: machine.equipmentName,
      weeklyForecasts: weeklyForecasts,
    );
  }

  int _getMachineOffset(String machineId) {
    int hash = 0;

    for (final unit in machineId.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }

    return (hash % 51) - 25;
  }
}
