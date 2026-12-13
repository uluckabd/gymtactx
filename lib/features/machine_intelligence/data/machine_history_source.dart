import 'package:gymtactx/features/machine_intelligence/model/machine_history_snapshot.dart';

abstract interface class MachineHistorySource {
  Future<MachineHistorySnapshot> loadHistory({
    required String gymId,
    required String machineId,
    required bool isDemo,
  });
}
