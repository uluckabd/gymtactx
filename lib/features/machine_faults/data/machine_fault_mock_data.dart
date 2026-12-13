import 'package:gymtactx/features/machine_faults/model/machine_fault.dart';
import 'package:gymtactx/features/machine_faults/model/machine_fault_status.dart';

class MachineFaultMockData {
  const MachineFaultMockData._();

  static List<MachineFault> getFaults(String gymId, {DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();

    return [
      MachineFault(
        id: 'fault_001',
        gymId: gymId,
        machineId: 'machine_001',
        machineName: 'Koşu Bandı',
        machineCode: 'TR-003',
        machineArea: 'Kardiyo Alanı',
        reportedByMemberId: 'member_001',
        reportedByMemberName: 'Ahmet Yılmaz',
        description: 'Motor çalışmıyor.',
        createdAt: now.subtract(const Duration(minutes: 30)),
        updatedAt: now,
        photoUrls: ['demo/fault_001_photo_1', 'demo/fault_001_photo_2'],
      ),

      MachineFault(
        id: 'fault_002',
        gymId: gymId,
        machineId: 'machine_002',
        machineName: 'Leg Press',
        machineCode: 'LP-002',
        machineArea: 'Ağırlık Alanı',
        reportedByMemberId: 'member_002',
        reportedByMemberName: 'Mehmet Kaya',
        description: 'Ağırlık mekanizması sıkışıyor.',
        createdAt: now.subtract(const Duration(hours: 2)),
        updatedAt: now,
        photoUrls: ['demo/fault_002_photo_1'],
      ),

      MachineFault(
        id: 'fault_003',
        gymId: gymId,
        machineId: 'machine_003',
        machineName: 'Cable Crossover',
        machineCode: 'CC-001',
        machineArea: 'Ağırlık Alanı',
        reportedByMemberId: 'member_003',
        reportedByMemberName: 'Zeynep Demir',
        description: 'Kablo değişimi gerekiyor.',
        status: MachineFaultStatus.underMaintenance,
        assignedCoachId: 'coach_001',
        createdAt: now.subtract(const Duration(hours: 3)),
        updatedAt: now,
        photoUrls: ['demo/fault_003_photo_1'],
      ),

      MachineFault(
        id: 'fault_004',
        gymId: gymId,
        machineId: 'machine_004',
        machineName: 'Eliptik Bisiklet',
        machineCode: 'EB-004',
        machineArea: 'Kardiyo Alanı',
        reportedByMemberId: 'member_004',
        reportedByMemberName: 'Emre Çelik',
        description: 'Makinenin ekranı çalışmıyor.',
        status: MachineFaultStatus.resolved,
        assignedCoachId: 'coach_001',
        createdAt: now.subtract(const Duration(days: 1)),
        updatedAt: now,
        resolvedAt: now,
      ),
      for (final days in [75, 38])
        MachineFault(
          id: 'fault_motor_$days',
          gymId: gymId,
          machineId: 'machine_001',
          machineName: 'Koşu Bandı',
          machineCode: 'TR-003',
          machineArea: 'Kardiyo Alanı',
          reportedByMemberId: 'member_001',
          reportedByMemberName: 'Ahmet Yılmaz',
          description: 'Motor çalışmıyor.',
          status: MachineFaultStatus.resolved,
          createdAt: now.subtract(Duration(days: days)),
          updatedAt: now.subtract(Duration(days: days - 2)),
          resolvedAt: now.subtract(Duration(days: days - 2)),
        ),
    ];
  }
}
