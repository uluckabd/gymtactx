import 'package:flutter/material.dart';
import '../../../product/widgets/app_image_viewer.dart';
import '../controller/machine_controller.dart';
import '../widget/machine_widgets.dart';
import 'machine_cost_page.dart';
import 'machine_forecast_page.dart';
import 'machine_maintenance_page.dart';
import 'machine_performance_pages.dart';

class MachineDetailPage extends StatelessWidget {
  const MachineDetailPage(this.controller, this.id, {super.key});
  final MachineController controller;
  final String id;
  @override
  Widget build(BuildContext context) => MachinePage(controller, id, mi.miOverview, (item) {
    final machine = item.maintenance.machine;
    final image = machine.hasImage ? NetworkImage(machine.imageUrl!) : null;
    final colors = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(color: colors.primaryContainer,
        child: Center(child: Icon(Icons.fitness_center, size: 56, color: colors.onPrimaryContainer)));
    return [
      ClipRRect(borderRadius: BorderRadius.circular(18), child: Semantics(
        button: true, label: mi.gymMachineViewImage,
        child: GestureDetector(
          onTap: () => AppImageViewer.show(context, title: machine.name, imageProvider: image),
          child: SizedBox(height: 160, child: image == null ? placeholder :
              Image(image: image, fit: BoxFit.cover, errorBuilder: (_, _, _) => placeholder)),
        ),
      )),
      MachinePanel(mi.miPair(machine.area, status(machine.status)), [
        RiskBadge(item.risk.score),
        metric(mi.miQuality, mi.miQualityLabels[item.risk.score.quality.index]),
        metric(mi.miTotalUsage, duration(item.usage.totalUsage)),
        metric(mi.miAvailability, percent(item.availability)),
        metric(mi.miPlanned, date(item.maintenance.nextPlannedAt)),
        Text(mi.miWarning),
      ]),
      machineLink(context, Icons.query_stats, mi.miForecast, MachineForecastPage(controller, id)),
      machineLink(context, Icons.bar_chart, mi.miUsage, MachineUsagePage(controller, id)),
      machineLink(context, Icons.report_outlined, mi.miFaults, MachineFaultAnalysisPage(controller, id)),
      machineLink(context, Icons.handyman_outlined, mi.miMaintenance, MachineMaintenancePage(controller, id)),
      machineLink(context, Icons.payments_outlined, mi.miCosts, MachineCostPage(controller, id)),
      machineLink(context, Icons.history, mi.miHistory, _HistoryPage(controller, id)),
    ];
  });
}

class _HistoryPage extends StatelessWidget {
  const _HistoryPage(this.controller, this.id);
  final MachineController controller;
  final String id;
  @override
  Widget build(BuildContext context) => MachinePage(controller, id, mi.miHistory, (item) {
    final snapshot = controller.history(id);
    final entries = <(DateTime, String, String)>[
      for (final r in snapshot.usageRecords)
        (r.startedAt, mi.miUsage, duration(r.duration)),
      for (final r in snapshot.faultRecords)
        (r.reportedAt, mi.miFault, r.fault.description),
      for (final r in snapshot.statusRecords)
        (r.changedAt, mi.miHistoryStatus, mi.miArrow(status(r.previousStatus), status(r.newStatus))),
      for (final r in item.maintenance.records)
        (r.completedAt ?? r.startedAt ?? r.scheduledAt, mi.miTypes[r.type.index], mi.miStatuses[r.status.index]),
    ]..sort((a, b) => b.$1.compareTo(a.$1));
    return [
      MachineChoice<int>(20, (count, more) => MachinePanel(mi.miHistory, [
        if (entries.isEmpty) Text(mi.miEmpty),
        for (final entry in entries.take(count))
          ListTile(contentPadding: EdgeInsets.zero, title: Text(entry.$2),
            subtitle: Text(mi.miJoin([date(entry.$1),
              TimeOfDay.fromDateTime(entry.$1.toLocal()).format(context), entry.$3]))),
        if (count < entries.length)
          TextButton(onPressed: () => more(count + 20), child: Text(mi.miMore)),
      ])),
    ];
  });
}
