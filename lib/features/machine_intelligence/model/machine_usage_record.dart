enum MachineUsageSource { manual, workout, sensor, demo }

class MachineUsageRecord {
  MachineUsageRecord({
    required this.id,
    required this.machineId,
    required this.gymId,
    required this.startedAt,
    required this.endedAt,
    required this.source,
    this.workoutId,
    this.setCount,
    this.repetitionCount,
  }) {
    if (!isValid) {
      throw ArgumentError('Invalid machine usage record.');
    }
  }

  final String id;
  final String machineId;
  final String gymId;

  final DateTime startedAt;
  final DateTime endedAt;

  final MachineUsageSource source;

  final String? workoutId;
  final int? setCount;
  final int? repetitionCount;

  Duration get duration => endedAt.difference(startedAt);

  double get durationMinutes => duration.inMilliseconds / 60000;

  bool get isDemo => source == MachineUsageSource.demo;

  bool get isValid =>
      id.trim().isNotEmpty &&
      machineId.trim().isNotEmpty &&
      gymId.trim().isNotEmpty &&
      endedAt.isAfter(startedAt) &&
      (workoutId == null || workoutId!.trim().isNotEmpty) &&
      (setCount == null || setCount! >= 0) &&
      (repetitionCount == null || repetitionCount! >= 0);
}
