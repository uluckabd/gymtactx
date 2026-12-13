import 'package:flutter/material.dart';
import '../controller/machine_controller.dart';
import '../model/machine_maintenance_policy.dart';
import '../model/machine_maintenance_record.dart';
import '../service/machine_maintenance_calendar.dart';
import '../widget/machine_widgets.dart';
import 'machine_service_editor.dart';

class MachineMaintenancePage extends StatelessWidget {
  const MachineMaintenancePage(this.controller, this.id, {super.key});
  final MachineController controller;
  final String id;

  @override
  Widget build(BuildContext context) => MachinePage(controller, id, mi.miMaintenance, (item) {
    final plan = item.maintenance;
    final calendar = const MachineMaintenanceCalendar().entries([plan]);
    final pending = plan.records.where((r) =>
        r.status == MachineMaintenanceStatus.scheduled ||
        r.status == MachineMaintenanceStatus.inProgress);
    return [
      MachinePanel(mi.miService, [
        metric(mi.miLast, date(plan.lastCompletedAt)),
        metric(mi.miSince, duration(plan.usageAfterMaintenance?.totalUsage)),
        metric(mi.miEstimate, date(plan.projections[MaintenanceScenario.current]?.earliest)),
        metric(mi.miPlanned, date(plan.nextPlannedAt)),
        metric(mi.miSuggest, date(plan.recommendedAt)),
        if (plan.overdueBy != null) metric(mi.miOverdue, duration(plan.overdueBy)),
        Text(mi.miSafety),
        FilledButton.icon(onPressed: () => editService(context, controller, id),
            icon: const Icon(Icons.add), label: Text(mi.miNew)),
      ], icon: Icons.handyman_outlined),
      MachinePanel(mi.miLimit, [
        if (item.isDemo) Text(mi.miDemoLimit),
        if (plan.progress.timeRatio == null && plan.progress.countRatio == null)
          Text(mi.miMissing),
        for (final entry in [
          (mi.miTotalUsage, plan.progress.timeRatio),
          (mi.miSessionLimit, plan.progress.countRatio),
        ])
          if (entry.$2 != null) ...[
            metric(entry.$1, percent(entry.$2)),
            LinearProgressIndicator(value: entry.$2!.clamp(0.0, 1.0).toDouble()),
          ],
      ]),
      for (final record in pending)
        _WorkOrder(controller, record),
      MachinePanel(mi.miCalendar, [
        if (calendar.isEmpty) Text(mi.miNoService),
        for (final event in calendar)
          if (event.status == null || event.status == MachineMaintenanceStatus.scheduled)
            metric(mi.miPair(mi.miTypes[event.type.index],
                event.status == null ? mi.miSuggest : mi.miPlanned),
                date(event.plannedAt ?? event.recommendedAt)),
        if (calendar.isNotEmpty && !calendar.any((e) =>
            e.status == null || e.status == MachineMaintenanceStatus.scheduled))
          Text(mi.miPlanOnly),
      ]),
      MachinePanel(mi.miServiceHistory, [
        if (plan.records.isEmpty) Text(mi.miNoService),
        for (final record in plan.records.reversed)
          ListTile(contentPadding: EdgeInsets.zero,
            title: Text(mi.miPair(mi.miTypes[record.type.index], mi.miStatuses[record.status.index])),
            subtitle: Text(mi.miJoin([
              date(record.completedAt ?? record.scheduledAt),
              if (record.description?.isNotEmpty ?? false) record.description!,
              if (record.cost != null) money(record.cost, record.currency!),
            ]))),
      ]),
      MachinePanel(mi.miParts, [
        if (plan.parts.isEmpty) Text(mi.miEmpty),
        for (final part in plan.parts.reversed) metric(part.part, date(part.at)),
      ]),
    ];
  });
}

class _WorkOrder extends StatelessWidget {
  const _WorkOrder(this.controller, this.record);
  final MachineController controller;
  final MachineMaintenanceRecord record;

  @override
  Widget build(BuildContext context) {
    final scheduled = record.status == MachineMaintenanceStatus.scheduled;
    void change(bool Function() action) {
      if (!controller.active || !context.mounted) return;
      final ok = action();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? mi.miDone : mi.saveFailed)));
    }
    return MachinePanel(mi.miPair(mi.miTypes[record.type.index], mi.miStatuses[record.status.index]), [
      Text(mi.miPair(date(record.scheduledAt),
          TimeOfDay.fromDateTime(record.scheduledAt.toLocal()).format(context))),
      if (record.isOverdue(DateTime.now())) Text(mi.miOverdue,
          style: TextStyle(color: Theme.of(context).colorScheme.error)),
      if (scheduled)
        FilledButton(onPressed: () => change(() =>
            controller.store.startMaintenance(record.id, asOf: DateTime.now())), child: Text(mi.miStart))
      else
        FilledButton(onPressed: () => editService(context, controller, record.machineId,
            record: record, complete: true), child: Text(mi.miComplete)),
      if (scheduled)
        OutlinedButton(onPressed: () async {
          final date = await pickServiceDate(context, record.scheduledAt);
          if (date == null || !context.mounted) return;
          change(() => controller.store.rescheduleMaintenance(record.id, date, asOf: DateTime.now()));
        }, child: Text(mi.miMove)),
      OutlinedButton(onPressed: () => editService(context, controller, record.machineId,
          record: record), child: Text(mi.miEdit)),
      TextButton(onPressed: () async {
        final confirmed = await showDialog<bool>(context: context, builder: (ctx) =>
          AlertDialog(title: Text(mi.miConfirm), actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(mi.cancel)),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(mi.miStop)),
          ]));
        if (confirmed == true && context.mounted) {
          change(() => controller.store.cancelMaintenance(record.id, asOf: DateTime.now()));
        }
      }, child: Text(mi.miStop)),
    ]);
  }
}
