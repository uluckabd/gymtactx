import 'package:gymtactx/features/coach/dashboard/model/coach_dashboard_model.dart';
import 'package:gymtactx/features/coach/dashboard/model/gym_status.dart';
import 'package:gymtactx/features/coach/dashboard/data/coach_dashboard_repository.dart';

class MockCoachDashboardRepository implements CoachDashboardRepository {
  final Map<String, CoachDashboardModel> _dashboards = {};

  static const Map<String, String> _gymNames = {
    'gym_001': 'GymtactX Fitness Center',
    'gym_002': 'Power Fitness Center',
    'gym_003': 'Elite Sports Club',
  };

  CoachDashboardModel _getDashboard(String gymId) {
    return _dashboards.putIfAbsent(gymId, () {
      final now = DateTime.now();

      return CoachDashboardModel(
        gymId: gymId,
        gymName: _gymNames[gymId] ?? gymId,
        currentOccupancy: 68,
        gymCapacity: 100,
        activeMemberCount: 142,
        faultyMachineCount: 2,
        gymStatus: GymStatus.good,
        updatedAt: now,
        occupancyUpdatedAt: now,
      );
    });
  }

  @override
  Future<CoachDashboardModel> fetchDashboard({required String gymId}) async {
    return _getDashboard(gymId);
  }

  @override
  Future<CoachDashboardModel> updateGymStatus({
    required String gymId,
    required GymStatus status,
  }) async {
    final current = _getDashboard(gymId);

    final updatedDashboard = current.copyWith(
      gymStatus: status,
      updatedAt: DateTime.now(),
    );

    _dashboards[gymId] = updatedDashboard;

    return updatedDashboard;
  }
}
