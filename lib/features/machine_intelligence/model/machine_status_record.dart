import 'package:gymtactx/features/gym_inventory/widget/gym_machine_status.dart';

class MachineStatusRecord {
  MachineStatusRecord({
    required this.id,
    required this.machineId,
    required this.gymId,
    required this.previousStatus,
    required this.newStatus,
    required this.changedAt,
    this.changedBy,
    this.reason,
    this.faultId,
    this.maintenanceId,
    this.isDemo = false,
  }) {
    if (!isValid) {
      throw ArgumentError('Invalid machine status record.');
    }
  }

  final String id;
  final String machineId;
  final String gymId;

  final GymMachineStatus previousStatus;
  final GymMachineStatus newStatus;

  final DateTime changedAt;
  final String? changedBy;

  final String? reason;
  final String? faultId;
  final String? maintenanceId;

  final bool isDemo;

  bool get isFaultTransition => newStatus == GymMachineStatus.faulty;

  bool get isMaintenanceTransition =>
      newStatus == GymMachineStatus.underMaintenance;

  bool get isReturnToService =>
      previousStatus != GymMachineStatus.active &&
      newStatus == GymMachineStatus.active;

  bool get isValid =>
      id.trim().isNotEmpty &&
      machineId.trim().isNotEmpty &&
      gymId.trim().isNotEmpty &&
      (changedBy == null || changedBy!.trim().isNotEmpty) &&
      previousStatus != newStatus;
}
