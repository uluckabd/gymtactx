import '../../coach/dashboard/data/coach_machine_forecast_mock_data.dart';
import '../../coach/dashboard/model/coach_machine_forecast.dart';
import '../../gym_inventory/data/gym_machine_usage_mock_data.dart';
import '../../gym_inventory/model/gym_machine.dart';
import '../../home/model/gym_occupancy_forecast.dart';
import '../model/coach_assistant_context.dart';
import '../model/coach_capacity_analysis.dart';
import 'coach_assistant_adapters.dart';

typedef CapacityInputs = ({
  CapacityReading? current,
  List<GymOccupancyForecast> week,
  Map<String, EquipmentCapacity> equipment,
  Map<String, CoachMachineForecast> projections,
  Set<String> faulty,
  Set<String> maintenance,
  DateTime? builtAt,
});

final class CoachCapacityAdapter {
  CoachCapacityAdapter(this.scope, this.dashboard, this.machines);

  final CoachAssistantScope scope;
  final DashboardAssistantGym dashboard;
  final IntelligenceAssistantMachines machines;
  List<GymMachine>? _inventory;
  List<GymOccupancyForecast>? _week;
  CapacityInputs? _cached;

  bool get active {
    final c = machines.controller;
    return scope.active && scope.isDemo && c.active && c.store.isDemo &&
        c.store.gymId == scope.gymId && c.faults.isCurrent() &&
        c.faults.gymId == scope.gymId && c.faults.coachId == scope.coachId;
  }

  Future<CapacityInputs> load(DateTime reference) async {
    if (!active) throw StateError('Invalid capacity scope');
    CapacityReading? current;
    try {
      final value = await dashboard.snapshot(scope);
      final people = value.currentOccupancy >= 0 ? value.currentOccupancy : null;
      final capacity = value.gymCapacity > 0 ? value.gymCapacity : null;
      current = (
        people: people,
        capacity: capacity,
        ratio: people == null || capacity == null ? null : value.occupancyRate,
        isOpen: value.isOpen,
        updatedAt: value.occupancyUpdatedAt,
        source: CapacitySource.dashboard,
      );
    } catch (_) {
      // Preserve independently available forecasts when the dashboard fails.
      scope.check();
    }
    if (!active) throw StateError('Expired capacity scope');
    final week = dashboard.week(scope, reference);
    final inventory = machines.controller.store.inventory.machines;
    if (!identical(inventory, _inventory) || !identical(week, _week)) {
      if (inventory.any((m) => m.gymId != scope.gymId)) {
        throw StateError('Invalid capacity inventory');
      }
      final usage = const GymMachineUsageMockData().getUsage(inventory);
      final forecasts = const CoachMachineForecastMockData().getForecasts(
        equipment: usage,
        gymForecasts: week,
      );
      final faulty = <String, int>{};
      final maintenance = <String, int>{};
      for (final m in inventory) {
        // Same type key as GymMachineUsageMockData.
        final key = m.name.trim().toLowerCase();
        if (m.isFaulty) faulty[key] = (faulty[key] ?? 0) + 1;
        if (m.isUnderMaintenance) maintenance[key] = (maintenance[key] ?? 0) + 1;
      }
      _cached = (
        current: null,
        week: week,
        equipment: Map<String, EquipmentCapacity>.unmodifiable({
          for (final u in usage)
            u.equipmentId: (
              usage: u,
              faulty: faulty[u.equipmentId] ?? 0,
              underMaintenance: maintenance[u.equipmentId] ?? 0,
            ),
        }),
        projections: Map<String, CoachMachineForecast>.unmodifiable({
          for (final f in forecasts) f.machineId: f,
        }),
        faulty: Set<String>.unmodifiable([
          for (final m in inventory) if (m.isFaulty) m.id,
        ]),
        maintenance: Set<String>.unmodifiable([
          for (final m in inventory) if (m.isUnderMaintenance) m.id,
        ]),
        builtAt: forecasts.isEmpty ? null : DateTime.now(),
      );
      _inventory = inventory;
      _week = week;
    }
    final data = _cached!;
    return (
      current: current,
      week: data.week,
      equipment: data.equipment,
      projections: data.projections,
      faulty: data.faulty,
      maintenance: data.maintenance,
      builtAt: data.builtAt,
    );
  }
}
