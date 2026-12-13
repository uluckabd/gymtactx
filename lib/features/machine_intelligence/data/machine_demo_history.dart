import '../../gym_inventory/data/gym_machine_usage_mock_data.dart';
import '../../gym_inventory/widget/gym_machine_status.dart';
import '../model/machine_maintenance_record.dart';
import '../model/machine_status_record.dart';
import '../model/machine_usage_record.dart';
import '../model/machine_usage_analysis.dart';
import 'machine_history_store.dart';

// Örnek bakım takvimi ve maliyetler üretici önerisi değildir.
void seedMachineDemoHistory(MachineHistoryStore store, DateTime referenceDate) {
  if (!store.isDemo || !store.isCurrent()) {
    throw StateError('Demo machine session required.');
  }

  const usage = GymMachineUsageMockData();
  final day = referenceDate.isUtc
      ? DateTime.utc(referenceDate.year, referenceDate.month, referenceDate.day)
      : DateTime(referenceDate.year, referenceDate.month, referenceDate.day);

  for (final machine in store.inventory.machines) {
    final id = machine.id;
    if (usage.dailySessions(machine, 1) > 0) {
      store.setDemoCoverage(
        id,
        MachineTimeRange(day.subtract(const Duration(days: 100)), referenceDate),
      );
    }
    final faults = store.readFaults().where((entry) =>
        entry.isDemo && entry.gymId == store.gymId && entry.machineId == id)
      .toList()..sort((a, b) => a.reportedAt.compareTo(b.reportedAt));

    for (var ago = 100; ago >= 1; ago--) {
      final start = day.subtract(Duration(days: ago));
      final count = usage.dailySessions(machine, ago);
      for (var slot = 0; slot < count; slot++) {
        final from = start.add(Duration(hours: 8 + slot));
        final to = from.add(Duration(minutes: 25 + slot % 4 * 5));
        if (faults.any((entry) =>
            to.isAfter(entry.reportedAt) &&
            !(entry.fault.resolvedAt?.isBefore(from) ?? false))) {
          continue;
        }
        store.addUsage(MachineUsageRecord(
          id: 'usage_${id}_${ago}_$slot',
          gymId: store.gymId,
          machineId: id,
          startedAt: from,
          endedAt: to,
          source: MachineUsageSource.demo,
        ));
      }
    }

    if (id == 'machine_005' || id == 'machine_002') {
      final due = id == 'machine_005' ? -4 : 3;
      for (var ago = due + 90; ago >= due; ago -= 30) {
        final date = day.subtract(Duration(days: ago)).add(
          const Duration(hours: 6),
        );
        final planned = ago == due;
        store.seedMaintenance(MachineMaintenanceRecord(
          id: 'service_${id}_$ago',
          machineId: id,
          gymId: store.gymId,
          type: id == 'machine_005'
              ? MachineMaintenanceType.periodic
              : MachineMaintenanceType.preventive,
          status: planned
              ? MachineMaintenanceStatus.scheduled
              : MachineMaintenanceStatus.completed,
          scheduledAt: date,
          completedAt: planned ? null : date.add(const Duration(hours: 1)),
          nextMaintenanceAt: planned ? null : date.add(const Duration(days: 30)),
          cost: planned ? null : 750,
          currency: 'TRY',
          isDemo: true,
        ), referenceDate);
      }
    }

    for (final entry in faults) {
      final resolved = entry.fault.resolvedAt;
      final serviceId = 'repair_${entry.id}';
      void transition(GymMachineStatus from, GymMachineStatus to, DateTime at) {
        store.addStatusRecord(MachineStatusRecord(
          id: '${entry.id}_${to.name}',
          gymId: store.gymId,
          machineId: id,
          previousStatus: from,
          newStatus: to,
          changedAt: at,
          changedBy: 'demo',
          faultId: entry.id,
          maintenanceId: to == GymMachineStatus.faulty ? null : serviceId,
          isDemo: true,
        ));
      }

      transition(GymMachineStatus.active, GymMachineStatus.faulty,
          entry.reportedAt.add(const Duration(minutes: 5)));
      if (resolved == null && !entry.fault.isUnderMaintenance) continue;

      final service = entry.reportedAt.add(const Duration(hours: 1));
      final completed = resolved?.subtract(const Duration(minutes: 30));
      transition(GymMachineStatus.faulty, GymMachineStatus.underMaintenance,
          service);
      store.seedMaintenance(MachineMaintenanceRecord(
        id: serviceId,
        gymId: store.gymId,
        machineId: id,
        type: MachineMaintenanceType.corrective,
        status: completed == null
            ? MachineMaintenanceStatus.inProgress
            : MachineMaintenanceStatus.completed,
        scheduledAt: service,
        startedAt: service,
        completedAt: completed,
        faultId: entry.id,
        replacedParts: completed != null && id == 'machine_001'
            ? const ['Motor kayışı']
            : const [],
        cost: completed == null ? null : 1500,
        currency: 'TRY',
        isDemo: true,
      ), referenceDate);
      if (completed != null) {
        transition(GymMachineStatus.underMaintenance, GymMachineStatus.active,
            completed);
      }
    }
  }
}
