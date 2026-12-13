import 'package:gymtactx/features/gym_inventory/data/gym_machine_repository.dart';
import 'package:gymtactx/features/gym_inventory/model/gym_machine.dart';
import 'package:gymtactx/features/gym_inventory/widget/gym_machine_status.dart';
import 'package:gymtactx/features/machine_faults/data/machine_fault_store.dart';
import 'package:gymtactx/features/machine_faults/model/machine_fault.dart';
import 'package:gymtactx/features/machine_faults/model/machine_fault_status.dart';
import 'package:gymtactx/features/machine_intelligence/data/machine_history_store.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_fault_history_entry.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_history_snapshot.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_maintenance_record.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_status_record.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_usage_analysis.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_usage_record.dart';

final now = DateTime.utc(2026, 4, 1);
DateTime ago(int d) => now.subtract(Duration(days: d));
const gym = 'gym_001';
const active = GymMachineStatus.active;
const broken = GymMachineStatus.faulty;
const repair = GymMachineStatus.underMaintenance;

GymMachine machine({String id = 'm', String name = 'Leg Press',
    GymMachineStatus status = active, String? image}) =>
    GymMachine(id: id, gymId: gym, name: name, code: id, area: 'Salon',
        status: status, imageUrl: image, updatedAt: ago(120));

MachineUsageRecord use(int day, {String? id, String mid = 'm',
    String gymId = gym, int hours = 1, bool demo = true, DateTime? start}) {
  final at = start ?? ago(day);
  return MachineUsageRecord(id: id ?? 'u$day', machineId: mid, gymId: gymId,
      startedAt: at, endedAt: at.add(Duration(hours: hours)),
      source: demo ? MachineUsageSource.demo : MachineUsageSource.manual);
}

MachineMaintenanceRecord service(int day, {String? id, double? cost,
    String currency = 'TRY', double? partsCost, bool planned = false,
    List<String> parts = const [], String mid = 'm'}) =>
    MachineMaintenanceRecord(id: id ?? 's$day', machineId: mid, gymId: gym,
        type: MachineMaintenanceType.periodic, scheduledAt: ago(day),
        status: planned ? MachineMaintenanceStatus.scheduled : MachineMaintenanceStatus.completed,
        completedAt: planned ? null : ago(day), cost: cost, currency: currency,
        partsCost: partsCost, replacedParts: parts, isDemo: true);

MachineStatusRecord change(int day, GymMachineStatus from, GymMachineStatus to) =>
    MachineStatusRecord(id: 't$day', machineId: 'm', gymId: gym, isDemo: true,
        previousStatus: from, newStatus: to, changedAt: ago(day));

MachineFaultHistoryEntry fault(int day, {String? id, String text = 'MOTOR arızası',
    bool resolved = true, bool confirmed = false, String mid = 'm'}) {
  final at = ago(day);
  final end = at.add(const Duration(hours: 6));
  return MachineFaultHistoryEntry(
    isDemo: true, confirmedFailureAt: confirmed ? at : null,
    repairStartedAt: confirmed ? at.add(const Duration(hours: 2)) : null,
    repairEndedAt: confirmed ? end : null,
    fault: MachineFault(id: id ?? 'f$day', machineId: mid, gymId: gym,
      machineName: mid, machineCode: mid, machineArea: 'Salon',
      reportedByMemberId: 'user', reportedByMemberName: 'Test', description: text,
      createdAt: at, updatedAt: resolved ? end : at,
      status: resolved ? MachineFaultStatus.resolved : MachineFaultStatus.reported,
      resolvedAt: resolved ? end : null),
  );
}

MachineHistorySnapshot snapshot({
  Iterable<MachineUsageRecord> uses = const [],
  Iterable<MachineMaintenanceRecord> services = const [],
  Iterable<MachineStatusRecord> statuses = const [],
  Iterable<MachineFaultHistoryEntry> faults = const [],
  int days = 180,
}) {
  final coverage = [if (days > 0) MachineTimeRange(ago(days), now)];
  return MachineHistorySnapshot(machineId: 'm', gymId: gym, isDemo: true,
      usageRecords: uses, maintenanceRecords: services, statusRecords: statuses,
      faultRecords: faults, usageCoverage: coverage, faultCoverage: coverage,
      statusBaseline: days > 0 ? (at: ago(days), status: active) : null);
}

class Rig {
  Rig({Iterable<GymMachine>? machines, List<MachineFaultHistoryEntry> reports = const []}) {
    inventory = GymMachineRepository(gymId: gym, initialMachines: machines ?? [machine()]);
    faults = MachineFaultStore(gymId: gym, coachId: 'coach_001',
        isCurrent: () => live, hasMachine: (id) => inventory.getMachine(id) != null,
        initialFaults: reports.map((e) => e.fault));
    store = MachineHistoryStore(inventory: inventory, isDemo: true,
        isCurrent: () => live, readFaults: () => faults.faults.map(
            (f) => MachineFaultHistoryEntry(fault: f, isDemo: true)));
  }

  bool live = true;
  late final GymMachineRepository inventory;
  late final MachineFaultStore faults;
  late final MachineHistoryStore store;

  void populate({String id = 'm', int recent = 2, int prior = 2}) {
    store.setDemoCoverage(id, MachineTimeRange(ago(180), now));
    for (var d = 90; d > 0; d--) {
      store.addUsage(use(d, mid: id, id: '$id-$d', hours: d <= 30 ? recent : prior));
    }
  }

  Future<MachineHistorySnapshot> load() =>
      store.loadHistory(gymId: gym, machineId: 'm', isDemo: true);
  void dispose() {
    live = false;
    store.dispose(); faults.dispose(); inventory.dispose();
  }
}
