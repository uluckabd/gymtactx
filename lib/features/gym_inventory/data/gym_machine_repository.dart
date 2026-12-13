import 'package:flutter/foundation.dart';
import 'package:gymtactx/features/gym_inventory/model/gym_machine.dart';

class GymMachineRepository extends ChangeNotifier {
  GymMachineRepository({
    required this.gymId,
    Iterable<GymMachine> initialMachines = const [],
  }) {
    for (final machine in initialMachines) {
      if (_isValid(machine) && !_machines.containsKey(machine.id)) {
        _machines[machine.id] = machine;
      }
    }
  }

  final String gymId;

  final Map<String, GymMachine> _machines = {};
  final Set<String> _retiredIds = {};
  List<GymMachine>? _snapshot;
  List<GymMachine>? _activeSnapshot;

  // Makine listesi

  List<GymMachine> get machines =>
      _snapshot ??= List.unmodifiable(_machines.values);

  // Toplam makine sayısı

  int get totalCount => _machines.length;

  // Çalışır durumdaki makineler

  List<GymMachine> get activeMachines => _activeSnapshot ??= List.unmodifiable(
    _machines.values.where((machine) => machine.isActive),
  );

  int get activeCount => activeMachines.length;

  int get unavailableCount => totalCount - activeCount;

  // Kimliğe göre makine bulma

  GymMachine? getMachine(String machineId) {
    return _machines[machineId];
  }

  // Yeni makine ekleme

  bool addMachine(GymMachine machine) {
    if (!_isValid(machine) ||
        _machines.containsKey(machine.id) ||
        _retiredIds.contains(machine.id)) {
      return false;
    }

    _machines[machine.id] = machine;

    _notifyInventoryChanged();

    return true;
  }

  // Makine güncelleme

  ({String machineId, String? actorId})? _update;

  /// Only valid during the synchronous notification for this update.
  String? actorForUpdate(String machineId) =>
      _update?.machineId == machineId ? _update?.actorId : null;

  bool updateMachine(GymMachine machine, {String? actorId}) {
    if (!_isValid(machine) || !_machines.containsKey(machine.id)) {
      return false;
    }

    _machines[machine.id] = machine;

    final previous = _update;
    _update = (machineId: machine.id, actorId:
        actorId == null || actorId.trim().isEmpty ? null : actorId.trim());
    try {
      _notifyInventoryChanged();
    } finally {
      _update = previous;
    }

    return true;
  }

  // Makine silme

  bool removeMachine(String machineId) {
    final removed = _machines.remove(machineId);

    if (removed == null) {
      return false;
    }

    _retiredIds.add(machineId);
    _notifyInventoryChanged();

    return true;
  }

  void _notifyInventoryChanged() {
    _snapshot = null;
    _activeSnapshot = null;
    notifyListeners();
  }

  // Veri doğrulama

  bool _isValid(GymMachine machine) {
    return gymId.trim().isNotEmpty &&
        machine.gymId == gymId &&
        machine.id.trim().isNotEmpty &&
        machine.name.trim().isNotEmpty;
  }
}
