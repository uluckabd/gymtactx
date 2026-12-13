import 'package:flutter/material.dart';
import '../../machine_faults/view/machine_faults_page.dart';
import '../controller/machine_controller.dart';
import '../model/machine_usage_analysis.dart';
import '../widget/machine_bars.dart';
import '../widget/machine_widgets.dart';

class MachineUsagePage extends StatelessWidget {
  const MachineUsagePage(this.controller, this.id, {super.key});
  final MachineController controller;
  final String id;
  @override
  Widget build(BuildContext context) => MachinePage(controller, id, mi.miUsage, (item) => [
    MachineChoice<int>(30, (days, change) {
      final usage = controller.usage(item, days);
      String hours(num n) => mi.miHours(n);
      double? value(Duration? d) => d == null ? null : d.inSeconds / 3600;
      MachineBars series(String name, List<MachineUsageBucket> data) => MachineBars(
        name, [for (final p in data) (date(p.range.start), value(p.usage))], format: hours,
      );
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        choices([7, 15, 30, 90], days, change, mi.miDays),
        const SizedBox(height: 12),
        MachinePanel(mi.miUsage, [
          if (usage.totalUsage == null) Text(mi.miMissing)
          else if (usage.coverageGaps.isNotEmpty) Text(mi.miPartial),
          metric(mi.miTotalUsage, duration(usage.totalUsage)),
          metric(mi.miCount, usage.sessionCount == null ? mi.miUnknown : mi.formatNumber(usage.sessionCount!)),
          metric(mi.miMean, duration(usage.averageSession)),
          metric(mi.miDaily, duration(usage.dailyAverage)),
          metric(mi.miPrevious, duration(usage.comparison.previous.usage)),
          metric(mi.miComparison, usage.comparison.percentChange == null ? mi.miUnknown :
              mi.formatPercentage(usage.comparison.percentChange!, decimalPlaces: 1)),
          metric(mi.miSince, duration(usage.usageSinceMaintenance)),
          if (usage.utilization != null) metric(mi.miUtilization, percent(usage.utilization)),
          if (usage.peakHours.isNotEmpty)
            Text(mi.miPair(mi.miPeaks, mi.miJoin(usage.peakHours.map(mi.miHour)))),
        ]),
        for (final bar in [
          series(mi.miDaily, usage.daily),
          series(mi.miWeekly, usage.weekly),
          series(mi.miMonthly, usage.monthly),
          MachineBars(mi.miHourly, [
            for (var h = 0; h < 24; h++) (mi.miHour(h), value(usage.hourly[h])),
          ], format: hours),
          MachineBars(mi.miWeekday, [
            for (var d = 0; d < 7; d++) (mi.miWeek[d], value(usage.weekdays[d])),
          ], format: hours),
        ]) Padding(padding: const EdgeInsets.only(top: 12), child: bar),
      ]);
    }),
  ]);
}

class MachineFaultAnalysisPage extends StatelessWidget {
  const MachineFaultAnalysisPage(this.controller, this.id, {super.key});
  final MachineController controller;
  final String id;
  @override
  Widget build(BuildContext context) => MachinePage(controller, id, mi.miFaults, (item) {
    final faults = item.faults;
    final reliability = faults.reliability;
    return [
      MachinePanel(mi.miRange, [
        if (faults.total == null) Text(mi.miMissing)
        else if (faults.gaps.isNotEmpty) Text(mi.miPartial),
        metric(mi.machineFaultsTitle, faults.total == null ? mi.miUnknown : mi.formatNumber(faults.total!)),
        metric(mi.miResolution, duration(reliability.meanResolution)),
        metric(mi.miDown, duration(faults.downtime.total)),
        if (reliability.mtbf != null) metric(mi.miMtbf, duration(reliability.mtbf)),
        if (reliability.mttr != null) metric(mi.miMttr, duration(reliability.mttr)),
      ]),
      MachineBars(mi.miMonthlyFaults, [
        for (final point in faults.monthly) (date(point.range.start), point.reports),
      ]),
      MachineBars(mi.miCategories, [
        for (final entry in faults.categories.entries)
          (mi.miCategory[entry.key.index], entry.value),
      ]),
      MachinePanel(mi.miRecurring, [
        if (faults.recurring.isEmpty) Text(faults.gaps.isEmpty ? mi.miEmpty : mi.miMissing),
        for (final group in faults.recurring)
          metric(mi.miCategory[group.category.index], mi.miRepeats(group.repeatCount)),
      ]),
      MachinePanel(mi.miRelation, [
        metric(mi.miBusy, number(faults.exposure.intenseRate)),
        metric(mi.miOther, number(faults.exposure.otherRate)),
        Text(mi.miInferred),
      ]),
      MachinePanel(mi.miTimeline, [
        if (faults.events.isEmpty) Text(mi.miEmpty),
        for (final event in faults.events.reversed)
          ListTile(contentPadding: EdgeInsets.zero, leading: const Icon(Icons.build_circle_outlined),
            title: Text(mi.miCategory[event.category.index]),
            subtitle: Text(mi.miPair(date(event.reportedAt), duration(event.resolution)))),
      ]),
      machineLink(context, Icons.report_outlined, mi.machineFaultsTitle,
          MachineFaultsPage(store: controller.faults)),
    ];
  });
}
