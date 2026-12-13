import 'package:gymtactx/features/gym_inventory/model/gym_machine.dart';
import 'package:gymtactx/features/home/model/live_equipment_usage.dart';

class GymMachineUsageMockData {
  const GymMachineUsageMockData();

  // Fiziksel envanter için örnek günlük kullanım sayıları.
  int dailySessions(GymMachine machine, int daysAgo) => switch (machine.id) {
    'machine_001' => 6,
    'machine_002' => 12,
    'machine_003' => 12 - daysAgo ~/ 10,
    'machine_004' => 2 + daysAgo ~/ 10,
    'machine_005' => 4,
    _ => 0,
  };

  List<LiveEquipmentUsage> getUsage(List<GymMachine> machines) {
    final groups = <String, List<GymMachine>>{};

    // Aynı türdeki makineleri gruplandır.

    for (final machine in machines) {
      final key = machine.name.trim().toLowerCase();

      groups.putIfAbsent(key, () => []).add(machine);
    }

    final now = DateTime.now();

    return List.unmodifiable(
      groups.entries.map((entry) {
        final items = entry.value;

        final activeMachines = items
            .where((machine) => machine.isActive)
            .toList();

        final occupiedCount = activeMachines.where(_isOccupied).length;

        return LiveEquipmentUsage(
          equipmentId: entry.key,
          equipmentName: items.first.name,
          totalCount: items.length,
          occupiedCount: occupiedCount,
          unavailableCount: items.length - activeMachines.length,
          updatedAt: now,
          isEstimated: true,
        );
      }),
    );
  }

  // Makine kimliğine göre sabit demo kullanım durumu.

  bool _isOccupied(GymMachine machine) {
    int hash = 0;

    for (final unit in machine.id.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }

    return hash % 100 < 60;
  }
}
