import 'package:flutter/foundation.dart';
import 'package:gymtactx/features/coach/dashboard/data/coach_dashboard_repository.dart';
import 'package:gymtactx/features/coach/dashboard/model/coach_dashboard_model.dart';
import 'package:gymtactx/features/coach/dashboard/model/dashboard_load_status.dart';
import 'package:gymtactx/features/coach/dashboard/model/gym_status.dart';
import 'package:gymtactx/features/home/model/gym_occupancy.dart';

class CoachDashboardController {
  CoachDashboardController({
    required CoachDashboardRepository repository,
    required String gymId,
  }) : _repository = repository,
       _gymId = gymId;

  final CoachDashboardRepository _repository;
  final String _gymId;

  bool _isDisposed = false;
  int _requestId = 0;

  CoachDashboardModel? _dashboard;

  final _loadStatus = ValueNotifier<DashboardLoadStatus>(
    DashboardLoadStatus.initial,
  );

  final _occupancy = ValueNotifier<GymOccupancy?>(null);
  final _occupancyRate = ValueNotifier<double>(0);
  final _activeMemberCount = ValueNotifier<int>(0);
  final _faultyMachineCount = ValueNotifier<int>(0);
  final _gymStatus = ValueNotifier<GymStatus?>(null);
  final _updatedAt = ValueNotifier<DateTime?>(null);
  final _isUpdating = ValueNotifier<bool>(false);

  // Read-only state

  String get gymId => _gymId;

  CoachDashboardModel? get dashboard => _dashboard;

  ValueListenable<DashboardLoadStatus> get loadStatus => _loadStatus;

  ValueListenable<GymOccupancy?> get occupancy => _occupancy;

  ValueListenable<double> get occupancyRate => _occupancyRate;

  ValueListenable<int> get activeMemberCount => _activeMemberCount;

  ValueListenable<int> get faultyMachineCount => _faultyMachineCount;

  ValueListenable<GymStatus?> get gymStatus => _gymStatus;

  ValueListenable<DateTime?> get updatedAt => _updatedAt;

  ValueListenable<bool> get isUpdating => _isUpdating;

  // Fetch dashboard data

  Future<void> loadDashboard() async {
    if (_isDisposed ||
        _isUpdating.value ||
        _loadStatus.value == DashboardLoadStatus.loading) {
      return;
    }

    final requestId = ++_requestId;

    _loadStatus.value = DashboardLoadStatus.loading;

    try {
      final result = await _repository.fetchDashboard(gymId: _gymId);

      if (!_isRequestValid(requestId)) return;

      _applyDashboard(result);

      _loadStatus.value = DashboardLoadStatus.success;
    } catch (_) {
      if (!_isRequestValid(requestId)) return;

      _loadStatus.value = DashboardLoadStatus.error;
    }
  }

  // Update gym status

  Future<bool> updateGymStatus(GymStatus status) async {
    if (_isDisposed ||
        _isUpdating.value ||
        _dashboard == null ||
        _loadStatus.value == DashboardLoadStatus.loading) {
      return false;
    }

    if (_gymStatus.value == status) return true;

    final requestId = ++_requestId;

    _isUpdating.value = true;

    try {
      final result = await _repository.updateGymStatus(
        gymId: _gymId,
        status: status,
      );

      if (!_isRequestValid(requestId)) return false;

      _applyDashboard(result);

      _loadStatus.value = DashboardLoadStatus.success;

      return true;
    } catch (_) {
      return false;
    } finally {
      if (_isRequestValid(requestId)) {
        _isUpdating.value = false;
      }
    }
  }

  // Apply incoming dashboard data

  void _applyDashboard(CoachDashboardModel dashboard) {
    if (dashboard.gymId != _gymId) {
      throw StateError('Dashboard gym ID mismatch.');
    }

    _dashboard = dashboard;

    _occupancyRate.value = dashboard.occupancyRate;
    _activeMemberCount.value = dashboard.activeMemberCount;
    _faultyMachineCount.value = dashboard.faultyMachineCount;
    _gymStatus.value = dashboard.gymStatus;
    _updatedAt.value = dashboard.updatedAt;

    _updateOccupancy(dashboard);
  }

  // Update occupancy only when its data changes

  void _updateOccupancy(CoachDashboardModel dashboard) {
    final current = _occupancy.value;

    final next = GymOccupancy(
      gymId: dashboard.gymId,
      gymName: dashboard.gymName,
      currentPeople: dashboard.currentOccupancy,
      capacity: dashboard.gymCapacity,
      isOpen: dashboard.isOpen,
      updatedAt: dashboard.occupancyUpdatedAt,
    );

    if (current != null &&
        current.gymId == next.gymId &&
        current.gymName == next.gymName &&
        current.currentPeople == next.currentPeople &&
        current.capacity == next.capacity &&
        current.isOpen == next.isOpen &&
        current.isEstimated == next.isEstimated &&
        current.updatedAt == next.updatedAt) {
      return;
    }

    _occupancy.value = next;
  }

  // Async request safety

  bool _isRequestValid(int requestId) {
    return !_isDisposed && requestId == _requestId;
  }

  // Lifecycle

  void dispose() {
    if (_isDisposed) return;

    _isDisposed = true;
    _requestId++;

    _loadStatus.dispose();
    _occupancy.dispose();
    _occupancyRate.dispose();
    _activeMemberCount.dispose();
    _faultyMachineCount.dispose();
    _gymStatus.dispose();
    _updatedAt.dispose();
    _isUpdating.dispose();
  }
}
