import 'package:flutter/foundation.dart';
import '../../gym_inventory/widget/gym_machine_status.dart';
import '../model/machine_usage_analysis.dart';
import 'package:gymtactx/features/gym_inventory/data/gym_machine_repository.dart';
import 'package:gymtactx/features/machine_intelligence/data/machine_history_source.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_fault_history_entry.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_history_snapshot.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_maintenance_record.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_status_record.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_usage_record.dart';

class MachineHistoryStore extends ChangeNotifier implements MachineHistorySource {
  MachineHistoryStore({
    required this.inventory,
    required this.isDemo,
    required this.isCurrent,
    required this.readFaults,
  });

  final GymMachineRepository inventory;
  final bool isDemo;
  final bool Function() isCurrent;
  final Iterable<MachineFaultHistoryEntry> Function() readFaults;

  String get gymId => inventory.gymId;

  final Map<String, MachineUsageRecord> _usageRecords = {};
  final Map<String, MachineTimeRange> _demoCoverage = {};

  void setDemoCoverage(String machineId, MachineTimeRange range) {
    _validateScope(gymId, machineId, true);
    _demoCoverage[machineId] = range;
    notifyListeners();
  }

  final Map<String, MachineMaintenanceRecord> _maintenanceRecords = {};

  final Map<String, MachineStatusRecord> _statusRecords = {};

  // Kullanım kaydı

  bool addUsage(MachineUsageRecord record) {
    _validateScope(record.gymId, record.machineId, record.isDemo);

    if (_usageRecords.containsKey(record.id)) {
      return false;
    }

    _usageRecords[record.id] = record;
    notifyListeners();

    return true;
  }

  // Bakım kaydı

  bool planMaintenance(MachineMaintenanceRecord record, {required DateTime asOf}) {
    _validateScope(record.gymId, record.machineId, record.isDemo);
    if (record.scheduledAt.isBefore(asOf) ||
        record.status != MachineMaintenanceStatus.scheduled) {
      return false;
    }
    return saveMaintenance(MachineMaintenanceRecord(
      id: record.id, gymId: record.gymId, machineId: record.machineId,
      isDemo: record.isDemo, type: record.type, status: record.status,
      scheduledAt: record.scheduledAt, recordedAt: asOf, faultId: record.faultId,
      cost: record.cost, partsCost: record.partsCost, currency: record.currency,
      description: record.description, performedBy: record.performedBy,
      replacedParts: record.replacedParts,
    ));
  }

  bool saveMaintenance(MachineMaintenanceRecord record) {
    _validateScope(record.gymId, record.machineId, record.isDemo);
    if (record.status != MachineMaintenanceStatus.scheduled ||
        _maintenanceRecords.containsKey(record.id) || _conflicts(record)) {
      return false;
    }
    _maintenanceRecords[record.id] = record;
    notifyListeners();
    return true;
  }

  // Import only the initial, already observed demo history.
  bool seedMaintenance(MachineMaintenanceRecord record, DateTime asOf) {
    _validateScope(record.gymId, record.machineId, true);
    if (!record.isDemo || _maintenanceRecords.containsKey(record.id) ||
        (record.completedAt?.isAfter(asOf) ?? false) ||
        (record.startedAt?.isAfter(asOf) ?? false) ||
        (record.status == MachineMaintenanceStatus.inProgress &&
            (record.startedAt ?? record.scheduledAt).isAfter(asOf)) ||
        _conflicts(record)) {
      return false;
    }
    _maintenanceRecords[record.id] = record;
    notifyListeners();
    return true;
  }

  bool _conflicts(MachineMaintenanceRecord record) =>
      _maintenanceRecords.values.any((other) =>
          other.id != record.id && other.machineId == record.machineId &&
          other.status != MachineMaintenanceStatus.cancelled &&
          other.type == record.type &&
          other.scheduledAt.isAtSameMomentAs(record.scheduledAt));

  bool rescheduleMaintenance(String id, DateTime date, {required DateTime asOf}) =>
      _change(id, MachineMaintenanceStatus.scheduled, asOf, date: date);

  bool startMaintenance(String id, {required DateTime asOf}) =>
      _change(id, MachineMaintenanceStatus.inProgress, asOf);

  bool cancelMaintenance(String id, {required DateTime asOf}) =>
      _change(id, MachineMaintenanceStatus.cancelled, asOf);

  bool updateMaintenanceDetails(
    String id, {
    required DateTime asOf,
    String? notes,
    String? performedBy,
    List<String>? parts,
    double? cost,
    double? partsCost,
    String? currency,
  }) {
    final record = _maintenanceRecords[id];
    if (record == null) return false;
    return _change(
      id, record.status, asOf, detailsOnly: true,
      notes: notes, performedBy: performedBy, parts: parts,
      cost: cost, partsCost: partsCost, currency: currency,
    );
  }

  bool completeMaintenance(
    String id, {
    required DateTime asOf,
    String? performedBy,
    String? notes,
    List<String>? parts,
    double? cost,
    double? partsCost,
    String? currency,
    DateTime? nextMaintenanceAt,
  }) => _change(
    id, MachineMaintenanceStatus.completed, asOf,
    performedBy: performedBy, notes: notes, parts: parts,
    cost: cost, partsCost: partsCost, currency: currency, next: nextMaintenanceAt,
  );

  bool _change(
    String id, MachineMaintenanceStatus target, DateTime asOf, {
    DateTime? date, String? performedBy, String? notes, List<String>? parts,
    double? cost, double? partsCost, String? currency, DateTime? next, bool detailsOnly = false,
  }) {
    if (!isCurrent()) throw StateError('Inactive machine session.');
    final old = _maintenanceRecords[id];
    if (old == null) return false;
    _validateScope(old.gymId, old.machineId, old.isDemo);
    if (currency != null && old.currency != null &&
        currency.trim().toUpperCase() != old.currency!.trim().toUpperCase() &&
        ((old.cost != null && cost == null) ||
         (old.partsCost != null && partsCost == null))) {
      return false;
    }
    final scheduled = old.status == MachineMaintenanceStatus.scheduled;
    final running = old.status == MachineMaintenanceStatus.inProgress;
    final completing = target == MachineMaintenanceStatus.completed;
    if ((old.recordedAt?.isAfter(asOf) ?? false) ||
        (!scheduled && !running) ||
        (completing && !running) ||
        (running && !detailsOnly && !completing &&
            target != MachineMaintenanceStatus.cancelled) ||
        (running && asOf.isBefore(old.startedAt ?? old.scheduledAt)) ||
        (date != null && date.isBefore(asOf)) ||
        (next != null && !next.isAfter(asOf))) {
      return false;
    }
    final updated = MachineMaintenanceRecord(
      id: id, gymId: gymId, machineId: old.machineId, isDemo: isDemo,
      type: old.type, status: target, faultId: old.faultId,
      scheduledAt: date ?? old.scheduledAt,
      recordedAt: asOf,
      startedAt: !detailsOnly && target == MachineMaintenanceStatus.inProgress
          ? asOf : old.startedAt,
      completedAt: completing ? asOf : null,
      nextMaintenanceAt: next,
      performedBy: performedBy ?? old.performedBy,
      description: notes ?? old.description,
      replacedParts: parts ?? old.replacedParts,
      cost: cost ?? old.cost, currency: currency ?? old.currency,
      partsCost: partsCost ?? old.partsCost,
    );
    if (_conflicts(updated)) return false;
    _maintenanceRecords[id] = updated;
    notifyListeners();
    return true;
  }

  // Durum değişikliği kaydı

  bool addStatusRecord(MachineStatusRecord record) {
    _validateScope(record.gymId, record.machineId, record.isDemo);

    if (_statusRecords.containsKey(record.id)) {
      return false;
    }

    _statusRecords[record.id] = record;
    notifyListeners();

    return true;
  }

  // Makine geçmişini yükleme

  @override
  Future<MachineHistorySnapshot> loadHistory({
    required String gymId,
    required String machineId,
    required bool isDemo,
  }) async {
    _validateScope(gymId, machineId, isDemo);

    final faults = readFaults().where(
      (record) =>
          record.gymId == gymId &&
          record.machineId == machineId &&
          record.isDemo == isDemo,
    );

    final demo = _demoCoverage[machineId];
    final latest = <String, MachineFaultHistoryEntry>{};
    for (final entry in faults) {
      if (entry.fault.updatedAt.isBefore(entry.reportedAt)) continue;
      final current = latest[entry.id];
      if (current == null ||
          !entry.fault.updatedAt.isBefore(current.fault.updatedAt)) {
        latest[entry.id] = entry;
      }
    }
    final snapshot = MachineHistorySnapshot(
      machineId: machineId,
      gymId: gymId,
      isDemo: isDemo,
      usageCoverage: [if (_demoCoverage[machineId] case final range?) range],
      // The demo generator starts all tracked machines in service.
      faultCoverage: [if (demo != null) demo],
      statusBaseline: demo == null
          ? null
          : (at: demo.start, status: GymMachineStatus.active),
      usageRecords: _usageRecords.values.where(
        (record) => record.machineId == machineId,
      ),
      maintenanceRecords: _maintenanceRecords.values.where(
        (record) => record.machineId == machineId,
      ),
      statusRecords: _statusRecords.values.where(
        (record) => record.machineId == machineId,
      ),
      faultRecords: latest.values,
    );

    if (!isCurrent()) {
      throw StateError('Machine session is no longer active.');
    }

    return snapshot;
  }

  // Oturum ve veri kapsamı kontrolü

  void _validateScope(String recordGymId, String machineId, bool recordIsDemo) {
    if (!isCurrent()) {
      throw StateError('Machine session is no longer active.');
    }

    if (recordGymId != gymId || recordIsDemo != isDemo) {
      throw ArgumentError('Invalid machine history scope.');
    }

    if (inventory.getMachine(machineId) == null) {
      throw ArgumentError('Machine not found in inventory.');
    }
  }
}
