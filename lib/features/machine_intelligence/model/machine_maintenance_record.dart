enum MachineMaintenanceType { periodic, preventive, corrective, inspection }

enum MachineMaintenanceStatus { scheduled, inProgress, completed, cancelled }

class MachineMaintenanceRecord {
  MachineMaintenanceRecord({
    required this.id,
    required this.machineId,
    required this.gymId,
    required this.type,
    required this.status,
    required this.scheduledAt,
    this.recordedAt,
    this.startedAt,
    this.completedAt,
    this.nextMaintenanceAt,
    this.performedBy,
    this.description,
    this.cost,
    this.partsCost,
    this.currency,
    this.faultId,
    this.isDemo = false,
    List<String> replacedParts = const [],
  }) : replacedParts = List.unmodifiable(replacedParts) {
    if (!isValid) {
      throw ArgumentError('Invalid machine maintenance record.');
    }
  }

  final String id;
  final String machineId;
  final String gymId;

  final MachineMaintenanceType type;
  final MachineMaintenanceStatus status;

  final DateTime scheduledAt;
  /// When this version became known, independent of the appointment.
  final DateTime? recordedAt;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final DateTime? nextMaintenanceAt;

  final String? performedBy;
  final String? description;
  final List<String> replacedParts;

  final double? cost;
  /// Included in cost, in the same currency. Never an additional charge.
  final double? partsCost;
  final String? currency;
  final String? faultId;

  final bool isDemo;

  bool get isCompleted => status == MachineMaintenanceStatus.completed;

  bool get isValid =>
      id.trim().isNotEmpty &&
      machineId.trim().isNotEmpty &&
      gymId.trim().isNotEmpty &&
      (isCompleted == (completedAt != null)) &&
      (status != MachineMaintenanceStatus.scheduled || startedAt == null) &&
      (completedAt == null || !completedAt!.isBefore(startedAt ?? scheduledAt)) &&
      replacedParts.every((part) => part.trim().isNotEmpty) &&
      (partsCost == null ||
          (partsCost!.isFinite && partsCost! >= 0 &&
              (cost == null || partsCost! <= cost!) &&
              currency != null && currency!.trim().isNotEmpty)) &&
      (nextMaintenanceAt == null ||
          (completedAt != null && nextMaintenanceAt!.isAfter(completedAt!))) &&
      (cost == null ||
          (cost!.isFinite &&
              cost! >= 0 &&
              currency != null &&
              currency!.trim().isNotEmpty));

  bool isOverdue(DateTime referenceDate) =>
      status == MachineMaintenanceStatus.scheduled &&
      scheduledAt.isBefore(referenceDate);
}
