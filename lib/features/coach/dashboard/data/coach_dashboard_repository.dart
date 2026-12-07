import '../model/coach_dashboard_model.dart';
import '../model/gym_status.dart';

abstract interface class CoachDashboardRepository {
  Future<CoachDashboardModel> fetchDashboard({required String gymId});

  Future<CoachDashboardModel> updateGymStatus({
    required String gymId,
    required GymStatus status,
  });
}
