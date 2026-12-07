import 'package:gymtactx/features/machine_faults/model/machine_fault_status.dart';

class MachineFault {
  MachineFault({
    required this.id,
    required this.gymId,
    required this.machineId,
    required this.machineName,
    required this.machineCode,
    required this.machineArea,
    required this.reportedByMemberId,
    required this.reportedByMemberName,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    this.status = MachineFaultStatus.reported,
    this.assignedCoachId,
    this.resolvedAt,
    List<String> photoUrls = const [],
  }) : photoUrls = List.unmodifiable(photoUrls);

  final String id;
  final String gymId;

  final String machineId;
  final String machineName;
  final String machineCode;
  final String machineArea;

  final String reportedByMemberId;
  final String reportedByMemberName;

  final String description;

  final List<String> photoUrls;

  final MachineFaultStatus status;

  final String? assignedCoachId;

  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? resolvedAt;

  bool get hasPhotos => photoUrls.isNotEmpty;

  int get photoCount => photoUrls.length;

  bool get isReported => status == MachineFaultStatus.reported;

  bool get isUnderMaintenance => status == MachineFaultStatus.underMaintenance;

  bool get isResolved => status == MachineFaultStatus.resolved;
}
