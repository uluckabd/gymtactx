import 'dart:math';

import 'package:gymtactx/features/gym_inventory/model/gym_machine.dart';
import 'package:gymtactx/features/machine_intelligence/data/machine_history_store.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_status_record.dart';

class MachineStatusHistoryTracker {
  MachineStatusHistoryTracker({
    required this.historyStore,
    required this.coachId,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now {
    if (coachId.trim().isEmpty) {
      throw ArgumentError('Invalid coach identity.');
    }

    _previousMachines = _readMachines();

    historyStore.inventory.addListener(_onInventoryChanged);
  }

  final MachineHistoryStore historyStore;
  final String coachId;

  final DateTime Function() _now;
  final Random _random = Random.secure();

  late Map<String, GymMachine> _previousMachines;

  Map<String, GymMachine> _readMachines() {
    return {
      for (final machine in historyStore.inventory.machines)
        machine.id: machine,
    };
  }

  void _onInventoryChanged() {
    if (!historyStore.isCurrent()) return;

    final currentMachines = _readMachines();
    final changedAt = _now();

    for (final machine in currentMachines.values) {
      final previous = _previousMachines[machine.id];

      if (previous == null || previous.status == machine.status) {
        continue;
      }

      final record = MachineStatusRecord(
        id: _createId(),
        machineId: machine.id,
        gymId: machine.gymId,
        previousStatus: previous.status,
        newStatus: machine.status,
        changedAt: changedAt,
        changedBy: historyStore.inventory.actorForUpdate(machine.id),
        isDemo: historyStore.isDemo,
      );

      historyStore.addStatusRecord(record);
    }

    _previousMachines = currentMachines;
  }

  String _createId() {
    return List.generate(
      16,
      (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  void dispose() {
    historyStore.inventory.removeListener(_onInventoryChanged);

    _previousMachines.clear();
  }
}
