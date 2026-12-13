import 'package:flutter/foundation.dart';
import '../model/machine_fault.dart';
import '../model/machine_fault_status.dart';

class MachineFaultStore extends ChangeNotifier {
  MachineFaultStore({
    required this.gymId,
    required this.coachId,
    required this.isCurrent,
    required this.hasMachine,
    required Iterable<MachineFault> initialFaults,
  }) : _faults = {
         for (final fault in initialFaults)
           if (fault.gymId == gymId && hasMachine(fault.machineId))
             fault.id: fault,
       };

  final String gymId;
  final String coachId;
  final bool Function() isCurrent;
  final bool Function(String) hasMachine;
  final Map<String, MachineFault> _faults;

  Iterable<MachineFault> get faults => isCurrent()
      ? _faults.values.where((fault) => hasMachine(fault.machineId))
      : const [];

  bool advance(MachineFault fault) {
    if (!isCurrent() ||
        !identical(_faults[fault.id], fault) ||
        !hasMachine(fault.machineId) ||
        fault.isResolved) {
      return false;
    }

    final now = DateTime.now();
    if (now.isBefore(fault.updatedAt)) return false;
    final resolving = fault.isUnderMaintenance;
    _faults[fault.id] = MachineFault(
      id: fault.id,
      gymId: gymId,
      machineId: fault.machineId,
      machineName: fault.machineName,
      machineCode: fault.machineCode,
      machineArea: fault.machineArea,
      reportedByMemberId: fault.reportedByMemberId,
      reportedByMemberName: fault.reportedByMemberName,
      description: fault.description,
      photoUrls: fault.photoUrls,
      createdAt: fault.createdAt,
      updatedAt: now,
      assignedCoachId: coachId,
      status: resolving
          ? MachineFaultStatus.resolved
          : MachineFaultStatus.underMaintenance,
      resolvedAt: resolving ? now : null,
    );
    notifyListeners();
    return true;
  }
}
