import 'package:gymtactx/features/gym_inventory/widget/gym_machine_status.dart'
    show GymMachineStatus;

class GymMachine {
  const GymMachine({
    required this.id,
    required this.gymId,
    required this.name,
    required this.code,
    required this.area,
    required this.updatedAt,
    this.status = GymMachineStatus.active,
    this.imageUrl,
  });

  final String id;
  final String gymId;

  final String name;
  final String code;
  final String area;

  final String? imageUrl;

  final GymMachineStatus status;
  final DateTime updatedAt;

  bool get hasImage => imageUrl != null && imageUrl!.trim().isNotEmpty;

  bool get isActive => status == GymMachineStatus.active;

  bool get isFaulty => status == GymMachineStatus.faulty;

  bool get isUnderMaintenance => status == GymMachineStatus.underMaintenance;
}
