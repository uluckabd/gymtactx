import '../../gym_inventory/widget/gym_machine_status.dart';

enum MaintenancePolicySource { manufacturer, technicalService, authorized, demo }

enum MaintenanceCriterion { calendar, usageTime, usageCount, condition, recurrence }

enum MaintenanceScenario { current, increased, decreased }

/// Only verified manufacturer specifications should use manufacturer.
class MachineMaintenancePolicy {
  MachineMaintenancePolicy({
    required this.gymId,
    required this.machineId,
    required this.isDemo,
    required this.source,
    this.calendarDays,
    this.usageLimit,
    this.sessionLimit,
    this.repeatLimit,
    this.commissionedAt,
    Set<GymMachineStatus> inspectWhen = const {},
  }) : inspectWhen = Set.unmodifiable(inspectWhen) {
    if (gymId.trim().isEmpty || machineId.trim().isEmpty ||
        (!isDemo && source == MaintenancePolicySource.demo) ||
        (calendarDays != null && (calendarDays! < 1 || calendarDays! > 365000)) ||
        (usageLimit != null && usageLimit! <= Duration.zero) ||
        (sessionLimit != null && sessionLimit! < 1) ||
        (repeatLimit != null && repeatLimit! < 1) ||
        !MaintenanceCriterion.values.any(supports)) {
      throw ArgumentError('Invalid maintenance policy.');
    }
  }

  final String gymId;
  final String machineId;
  final bool isDemo;
  final MaintenancePolicySource source;
  final int? calendarDays;
  final Duration? usageLimit;
  final int? sessionLimit;
  /// Number of repeats beyond the first report in the analysis window.
  final int? repeatLimit;
  final DateTime? commissionedAt;
  final Set<GymMachineStatus> inspectWhen;

  bool supports(MaintenanceCriterion criterion) => switch (criterion) {
    MaintenanceCriterion.calendar => calendarDays != null,
    MaintenanceCriterion.usageTime => usageLimit != null,
    MaintenanceCriterion.usageCount => sessionLimit != null,
    MaintenanceCriterion.condition => inspectWhen.isNotEmpty,
    MaintenanceCriterion.recurrence => repeatLimit != null,
  };
}

class MaintenancePlanningOptions {
  MaintenancePlanningOptions({
    this.increased = 1.25,
    this.decreased = 0.75,
    this.sampleDays = 30,
    this.notice = const Duration(days: 7),
  }) {
    if (!increased.isFinite || increased <= 1 ||
        !decreased.isFinite || decreased <= 0 || decreased >= 1 ||
        sampleDays < 7 || sampleDays > 90 || notice.isNegative) {
      throw ArgumentError('Invalid maintenance planning options.');
    }
  }

  final double increased;
  final double decreased;
  final int sampleDays;
  final Duration notice;

  double factor(MaintenanceScenario scenario) => switch (scenario) {
    MaintenanceScenario.current => 1,
    MaintenanceScenario.increased => increased,
    MaintenanceScenario.decreased => decreased,
  };
}
