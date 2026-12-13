import '../../gym_inventory/widget/gym_machine_status.dart';
import 'machine_usage_analysis.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_usage_record.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_maintenance_record.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_status_record.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_fault_history_entry.dart';

class MachineHistorySnapshot {
  MachineHistorySnapshot({
    required this.machineId,
    required this.gymId,
    required this.isDemo,
    required Iterable<MachineUsageRecord> usageRecords,
    required Iterable<MachineMaintenanceRecord> maintenanceRecords,
    required Iterable<MachineStatusRecord> statusRecords,
    Iterable<MachineFaultHistoryEntry> faultRecords = const [],
    Iterable<MachineTimeRange> usageCoverage = const [],
    Iterable<MachineTimeRange> faultCoverage = const [],
    this.statusBaseline,
  }) : faultCoverage = List.unmodifiable(faultCoverage),
       usageCoverage = List.unmodifiable(usageCoverage),
       usageRecords = List.unmodifiable(usageRecords),
       maintenanceRecords = List.unmodifiable(maintenanceRecords),
       statusRecords = List.unmodifiable(statusRecords),
       faultRecords = List.unmodifiable(faultRecords) {
    if (machineId.trim().isEmpty || gymId.trim().isEmpty || !_hasValidScope) {
      throw ArgumentError('Invalid machine history scope.');
    }
  }

  final String machineId;
  final String gymId;
  final bool isDemo;

  final List<MachineUsageRecord> usageRecords;
  final List<MachineTimeRange> usageCoverage;
  final List<MachineTimeRange> faultCoverage;
  /// Start of a continuous physical status log, independent of fault reports.
  final ({DateTime at, GymMachineStatus status})? statusBaseline;
  final List<MachineMaintenanceRecord> maintenanceRecords;
  final List<MachineStatusRecord> statusRecords;
  final List<MachineFaultHistoryEntry> faultRecords;
  bool get hasData =>
      usageRecords.isNotEmpty ||
      maintenanceRecords.isNotEmpty ||
      statusRecords.isNotEmpty ||
      faultRecords.isNotEmpty;

  bool _matchesScope(
    String recordMachineId,
    String recordGymId,
    bool recordIsDemo,
  ) {
    return recordMachineId == machineId &&
        recordGymId == gymId &&
        recordIsDemo == isDemo;
  }

  bool get _hasValidScope =>
      usageRecords.every(
        (record) =>
            _matchesScope(record.machineId, record.gymId, record.isDemo),
      ) &&
      maintenanceRecords.every(
        (record) =>
            _matchesScope(record.machineId, record.gymId, record.isDemo),
      ) &&
      statusRecords.every(
        (record) =>
            _matchesScope(record.machineId, record.gymId, record.isDemo),
      ) &&
      faultRecords.every(
        (record) =>
            _matchesScope(record.machineId, record.gymId, record.isDemo),
      );
}
