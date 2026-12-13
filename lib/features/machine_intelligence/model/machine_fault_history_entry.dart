import 'package:gymtactx/features/machine_faults/model/machine_fault.dart';

enum MachineFaultCategory {
  mechanical, electrical, motor, cablePulley, weightMechanism,
  displayElectronics, wear, fastener, other, unknown,
}

class MachineFaultHistoryEntry {
  MachineFaultHistoryEntry({
    required this.fault,
    required this.isDemo,
    this.category,
    this.confirmedFailureAt,
    this.repairStartedAt,
    this.repairEndedAt,
  }) {
    if (id.trim().isEmpty || gymId.trim().isEmpty || machineId.trim().isEmpty ||
        fault.updatedAt.isBefore(reportedAt) ||
        (fault.resolvedAt?.isBefore(reportedAt) ?? false) ||
        (repairStartedAt != null && repairEndedAt != null &&
            !repairEndedAt!.isAfter(repairStartedAt!))) {
      throw ArgumentError('Invalid machine fault history.');
    }
  }

  final MachineFaultCategory? category;
  final DateTime? confirmedFailureAt;
  final DateTime? repairStartedAt;
  final DateTime? repairEndedAt;

  final MachineFault fault;
  final bool isDemo;

  String get id => fault.id;

  String get machineId => fault.machineId;

  String get gymId => fault.gymId;

  DateTime get reportedAt => fault.createdAt;

  bool get isResolved => fault.isResolved;

  Duration? get resolutionDuration {
    final resolvedAt = fault.resolvedAt;

    if (!isResolved || resolvedAt == null || resolvedAt.isBefore(reportedAt)) {
      return null;
    }

    return resolvedAt.difference(reportedAt);
  }
}
