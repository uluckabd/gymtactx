import '../../home/model/gym_occupancy.dart';
import '../../home/model/live_equipment_usage.dart';
import 'coach_assistant_context.dart';

enum CapacitySource { dashboard, homeForecast, inventoryUsage, machineForecast }

typedef CapacityReading = ({
  int? people,
  int? capacity,
  double? ratio,
  bool isOpen,
  DateTime updatedAt,
  CapacitySource source,
});

typedef EquipmentCapacity = ({
  LiveEquipmentUsage usage,
  int faulty,
  int underMaintenance,
});

final class CapacityForecastPoint {
  CapacityForecastPoint(this.hour, this.gymPercent, this.level,
      Map<String, double> equipmentPercent)
      : equipmentPercent = Map.unmodifiable(equipmentPercent);

  final int hour;
  final double gymPercent;
  final GymOccupancyLevel level;

  /// Keys are dashboard equipment groups, never physical machine IDs.
  final Map<String, double> equipmentPercent;

  Iterable<String> get busyGroups => equipmentPercent.keys.where((id) =>
      GymOccupancyLevelExtension.fromRatio(equipmentPercent[id]! / 100) ==
          GymOccupancyLevel.high);
}

final class WeekdayCapacityForecast {
  WeekdayCapacityForecast(this.weekday, this.generatedAt,
      Iterable<CapacityForecastPoint> points)
      : points = List.unmodifiable(points);

  final int weekday;
  final DateTime generatedAt;
  final List<CapacityForecastPoint> points;

  double get meanSamplePercent =>
      points.fold<double>(0, (total, p) => total + p.gymPercent) / points.length;

  List<int> _extreme(bool peak) {
    if (points.isEmpty) return const [];
    final target = points.map((p) => p.gymPercent).reduce(
        (a, b) => (peak ? a > b : a < b) ? a : b);
    return [for (final point in points) if (point.gymPercent == target) point.hour];
  }

  List<int> get peakHours => _extreme(true);
  List<int> get quietestHours => _extreme(false);
}

typedef CapacitySlot = ({
  DateTime at,
  CapacityForecastPoint forecast,
  Set<String> constrainedGroups,
  Set<String> reducedCapacityGroups,
  Set<String> routineMaintenanceGroups,
});

final class CoachCapacityAnalysis {
  CoachCapacityAnalysis({
    required this.scope,
    required this.reference,
    required this.current,
    required this.equipment,
    required this.week,
    required this.upcoming,
    required this.faultyMachineIds,
    required this.maintenanceMachineIds,
    required this.machineForecastBuiltAt,
  });

  final CoachAssistantScope scope;
  final DateTime reference;
  final CapacityReading? current;
  final Map<String, EquipmentCapacity> equipment;
  final Map<int, WeekdayCapacityForecast> week;
  final List<CapacitySlot> upcoming;
  final Set<String> faultyMachineIds, maintenanceMachineIds;
  final DateTime? machineForecastBuiltAt;
  CapacitySource get gymForecastSource => CapacitySource.homeForecast;
  CapacitySource get usageSource => CapacitySource.inventoryUsage;
  CapacitySource get machineForecastSource => CapacitySource.machineForecast;

  WeekdayCapacityForecast? get today => week[reference.weekday];
  WeekdayCapacityForecast? get tomorrow =>
      week[DateTime(reference.year, reference.month, reference.day + 1).weekday];

  /// Monday through Sunday. Differences compare forecasts, never attendance.
  Map<int, double> get forecastChangePoints {
    final changes = <int, double>{};
    for (var day = DateTime.tuesday; day <= DateTime.sunday; day++) {
      final previous = week[day - 1];
      final current = week[day];
      if (previous == null || current == null) continue;
      final prior = {for (final p in previous.points) p.hour: p.gymPercent};
      final deltas = [
        for (final p in current.points)
          if (prior[p.hour] case final value?) p.gymPercent - value,
      ];
      if (deltas.isNotEmpty) {
        changes[day] = deltas.reduce((a, b) => a + b) / deltas.length;
      }
    }
    return Map.unmodifiable(changes);
  }

  int? _sum(int Function(LiveEquipmentUsage) select) => equipment.isEmpty
      ? null
      : equipment.values.fold<int>(0, (n, group) => n + select(group.usage));

  int? get occupied => _sum((u) => u.occupiedCount);
  int? get available => _sum((u) => u.availableCount);
  int? get unavailable => _sum((u) => u.unavailableCount);

  List<LiveEquipmentUsage> get busiestFirst => [
    for (final group in equipment.values)
      if (!group.usage.isUnavailable) group.usage,
  ]..sort((a, b) => b.occupancyRatio.compareTo(a.occupancyRatio));

  List<LiveEquipmentUsage> get mostInUseFirst => [
    for (final group in equipment.values)
      if (group.usage.occupiedCount > 0) group.usage,
  ]..sort((a, b) => b.occupiedCount.compareTo(a.occupiedCount));

  Iterable<String> get constrainedNow => equipment.keys.where((id) {
    final usage = equipment[id]!.usage;
    return usage.isUnavailable || usage.isFullyOccupied;
  });

  Iterable<CapacitySlot> get coachSupportSlots => upcoming.where(
      (s) => s.forecast.level == GymOccupancyLevel.high);
  Iterable<CapacitySlot> get routineMaintenanceSlots =>
      upcoming.where((s) => s.routineMaintenanceGroups.isNotEmpty);
}
