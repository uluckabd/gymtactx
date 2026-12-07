import 'package:gymtactx/features/coach/dashboard/model/gym_status.dart';

class CoachDashboardModel {
  const CoachDashboardModel({
    required this.gymId,
    required this.gymName,
    required this.currentOccupancy,
    required this.gymCapacity,
    required this.activeMemberCount,
    required this.faultyMachineCount,
    required this.gymStatus,
    required this.updatedAt,
    required this.occupancyUpdatedAt,
  });

  final String gymId;
  final String gymName;

  final int currentOccupancy;
  final int gymCapacity;
  final int activeMemberCount;
  final int faultyMachineCount;

  final GymStatus gymStatus;

  final DateTime updatedAt;
  final DateTime occupancyUpdatedAt;

  bool get isOpen =>
      gymStatus != GymStatus.closed && gymStatus != GymStatus.maintenance;

  double get occupancyRate =>
      gymCapacity > 0 ? currentOccupancy / gymCapacity : 0.0;

  CoachDashboardModel copyWith({
    String? gymName,
    int? currentOccupancy,
    int? gymCapacity,
    int? activeMemberCount,
    int? faultyMachineCount,
    GymStatus? gymStatus,
    DateTime? updatedAt,
    DateTime? occupancyUpdatedAt,
  }) {
    return CoachDashboardModel(
      gymId: gymId,
      gymName: gymName ?? this.gymName,
      currentOccupancy: currentOccupancy ?? this.currentOccupancy,
      gymCapacity: gymCapacity ?? this.gymCapacity,
      activeMemberCount: activeMemberCount ?? this.activeMemberCount,
      faultyMachineCount: faultyMachineCount ?? this.faultyMachineCount,
      gymStatus: gymStatus ?? this.gymStatus,
      updatedAt: updatedAt ?? this.updatedAt,
      occupancyUpdatedAt: occupancyUpdatedAt ?? this.occupancyUpdatedAt,
    );
  }
}
