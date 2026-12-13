import '../model/machine_maintenance_analysis.dart';
import '../model/machine_maintenance_policy.dart';
import '../model/machine_maintenance_record.dart';

class MachineMaintenanceCalendar {
  const MachineMaintenanceCalendar();

  /// Null period returns the entire history and upcoming work.
  List<MaintenanceCalendarEntry> entries(
    Iterable<MachineMaintenanceAnalysis> analyses, {
    MaintenanceCalendarPeriod? period,
  }) {
    final result = <MaintenanceCalendarEntry>[];
    final seen = <String>{};
    MachineMaintenanceAnalysis? first;
    for (final analysis in analyses) {
      first ??= analysis;
      final machine = analysis.machine;
      if (first.machine.gymId != machine.gymId ||
          first.faults.usage.isDemo != analysis.faults.usage.isDemo ||
          first.gymUtcOffset != analysis.gymUtcOffset ||
          first.asOf != analysis.asOf || !seen.add(machine.id)) {
        throw ArgumentError('Mixed calendar scope or duplicate machine.');
      }
      final today = analysis.local(analysis.asOf);
      final start = DateTime.utc(today.year, today.month, today.day);
      final suggested = analysis.recommendedAt;
      final estimate = analysis.projections[MaintenanceScenario.current]?.earliest;
      final inspection = [MaintenanceCriterion.condition, MaintenanceCriterion.recurrence]
          .any((key) => analysis.dueDates[key] == suggested && suggested != null);
      final suggestedType = inspection ? MachineMaintenanceType.inspection :
          analysis.completed.lastOrNull?.nextMaintenanceAt == suggested &&
              suggested != null ? analysis.completed.last.type :
              MachineMaintenanceType.preventive;
      bool matches(MachineMaintenanceRecord r) =>
          r.type == suggestedType || (!inspection &&
              (r.type == MachineMaintenanceType.periodic ||
               r.type == MachineMaintenanceType.preventive));
      final linked = analysis.records.where((r) => matches(r) &&
          (r.status == MachineMaintenanceStatus.scheduled ||
           r.status == MachineMaintenanceStatus.inProgress)).firstOrNull;

      void add(MachineMaintenanceRecord? record, bool attach) {
        final date = record?.completedAt ?? record?.scheduledAt ?? suggested!;
        if (period != null) {
          final local = analysis.local(date);
          final day = DateTime.utc(local.year, local.month, local.day);
          final delta = day.difference(start).inDays;
          if (delta < 0 || delta >= period.days) return;
        }
        result.add((
          gymId: machine.gymId,
          machineId: machine.id,
          machineName: machine.name,
          isDemo: analysis.faults.usage.isDemo,
          recordId: record?.id,
          type: record?.type ?? suggestedType,
          status: record?.status,
          plannedAt: record?.scheduledAt,
          completedAt: record?.completedAt,
          estimatedAt: attach ? estimate : null,
          recommendedAt: attach ? suggested : null,
          priority: analysis.priority,
          reasons: analysis.reasons,
        ));
      }

      for (final record in analysis.records) {
        add(record, record == linked);
      }
      if (linked == null && suggested != null) add(null, true);
    }

    DateTime date(MaintenanceCalendarEntry item) =>
        item.completedAt ?? item.plannedAt ?? item.recommendedAt!;
    result.sort((a, b) => date(a).compareTo(date(b)));
    return List.unmodifiable(result);
  }
}
