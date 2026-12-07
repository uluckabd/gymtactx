import 'package:gymtactx/features/gym_inventory/model/gym_machine.dart';
import 'package:gymtactx/features/gym_inventory/widget/gym_machine_status.dart';

class GymMachineMockData {
  const GymMachineMockData._();

  static List<GymMachine> getMachines(String gymId) {
    final now = DateTime.now();

    return [
      GymMachine(
        id: 'machine_001',
        gymId: gymId,
        name: 'Koşu Bandı',
        code: 'TR-003',
        area: 'Kardiyo Alanı',
        status: GymMachineStatus.faulty,
        updatedAt: now,
      ),
      GymMachine(
        id: 'machine_002',
        gymId: gymId,
        name: 'Leg Press',
        code: 'LP-002',
        area: 'Ağırlık Alanı',
        status: GymMachineStatus.faulty,
        updatedAt: now,
      ),
      GymMachine(
        id: 'machine_003',
        gymId: gymId,
        name: 'Cable Crossover',
        code: 'CC-001',
        area: 'Ağırlık Alanı',
        status: GymMachineStatus.underMaintenance,
        updatedAt: now,
      ),
      GymMachine(
        id: 'machine_004',
        gymId: gymId,
        name: 'Eliptik Bisiklet',
        code: 'EB-004',
        area: 'Kardiyo Alanı',
        updatedAt: now,
      ),
      GymMachine(
        id: 'machine_005',
        gymId: gymId,
        name: 'Chest Press',
        code: 'CP-005',
        area: 'Ağırlık Alanı',
        updatedAt: now,
      ),
      GymMachine(
        id: 'machine_006',
        gymId: gymId,
        name: 'Lat Pulldown',
        code: 'LT-006',
        area: 'Ağırlık Alanı',
        updatedAt: now,
      ),
    ];
  }
}
