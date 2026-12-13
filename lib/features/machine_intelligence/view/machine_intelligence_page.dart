import 'package:flutter/material.dart';
import '../../gym_inventory/widget/gym_machine_status.dart';
import '../controller/machine_controller.dart';
import '../model/gym_machine_economic_summary.dart';
import '../model/machine_economic_analysis.dart';
import '../model/machine_risk_assessment.dart';
import '../widget/machine_risk_chart.dart';
import '../widget/machine_widgets.dart';
import 'machine_detail_page.dart';

class MachineDashboardCard extends StatelessWidget {
  const MachineDashboardCard(this.controller, {super.key});
  final MachineController controller;
  @override
  Widget build(BuildContext context) => MachineData(controller, (summary) =>
    MachinePanel(mi.miTitle, [
      if (summary.isDemo) Text(mi.miDemo),
      _Summary(summary),
      const Divider(),
      Text(mi.miRisk, style: Theme.of(context).textTheme.titleMedium),
      ValueListenableBuilder<String?>(
        valueListenable: controller.selected,
        builder: (_, id, _) {
          final item = controller.find(id ?? '') ?? summary.machines.first;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            DropdownButton<String>(
              isExpanded: true,
              value: item.machineId,
              items: [
                for (final row in summary.machines)
                  DropdownMenuItem(value: row.machineId, child: Text(
                    mi.miPair(row.maintenance.machine.name, row.maintenance.machine.code),
                    overflow: TextOverflow.ellipsis,
                  )),
              ],
              onChanged: (value) => controller.selected.value = value,
            ),
            MachineRiskChart(item.forecast, key: ValueKey(item.machineId), compact: true),
          ]);
        },
      ),
      FilledButton.icon(onPressed: () => pushMachine(context, MachineIntelligencePage(controller)),
          icon: const Icon(Icons.insights), label: Text(mi.miDetails)),
    ], icon: Icons.precision_manufacturing_outlined),
  );
}

class _Summary extends StatelessWidget {
  const _Summary(this.data);
  final GymMachineEconomicSummary data;
  @override
  Widget build(BuildContext context) {
    final risk = data.risk;
    final scheme = Theme.of(context).colorScheme;
    final counts = [
      (mi.gymMachineTotal, risk.total),
      for (final level in [MachineRiskLevel.low, MachineRiskLevel.moderate,
          MachineRiskLevel.high, MachineRiskLevel.critical, MachineRiskLevel.insufficient])
        (mi.miLevels[level.index], risk.counts[level]!),
      (mi.miOverdue, risk.overdue.length),
      (mi.miPriority, risk.priority.length),
      (mi.miTech, risk.technicalReview.length),
      (mi.miUpcoming, risk.upcoming.length),
    ];
    return LayoutBuilder(builder: (_, box) => Wrap(spacing: 8, runSpacing: 8,
      children: [
        for (final count in counts)
          Container(
            width: box.maxWidth < 210 ? box.maxWidth : (box.maxWidth - 8) / 2,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: scheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(mi.formatNumber(count.$2), style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(color: scheme.primary, fontWeight: FontWeight.bold)),
              Text(count.$1),
            ]),
          ),
      ],
    ));
  }
}

class MachineIntelligencePage extends StatelessWidget {
  const MachineIntelligencePage(this.controller, {super.key});
  final MachineController controller;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(mi.miTitle), actions: [
      IconButton(onPressed: controller.refresh, tooltip: mi.miRefresh, icon: const Icon(Icons.refresh)),
    ]),
    body: SafeArea(child: MachineData(controller, (data) {
      final risk = data.risk;
      Widget list(String title, List<MachineRiskAssessment> items) => MachinePanel(title, [
        if (items.isEmpty) Text(mi.miEmpty),
        for (final item in items) _Row(controller, controller.find(item.machineId)!),
      ]);
      return ListView(padding: const EdgeInsets.all(16), children: [
        MachinePanel(mi.miGym, [
          if (data.isDemo) Text(mi.miDemoInfo),
          _Summary(data),
          Text(mi.miWarning, style: Theme.of(context).textTheme.bodySmall),
          for (final state in GymMachineStatus.values)
            metric(status(state), mi.formatNumber(data.machines.where((m) =>
                m.risk.status == state).length)),
          metric(mi.miAvailability, percent(data.availability)),
          metric(mi.miUtilization, percent(data.utilization)),
          if (data.totals.isEmpty) Text(mi.miMissing),
          for (final total in data.totals.entries)
            metric(mi.miPrice, money(total.value, total.key)),
        ], icon: Icons.dashboard_outlined),
        const SizedBox(height: 14),
        _Inventory(controller, data),
        const SizedBox(height: 14),
        list(mi.miPriority, risk.priority),
        const SizedBox(height: 14),
        list(mi.miOverdue, risk.overdue),
        const SizedBox(height: 14),
        list(mi.miUpcoming, risk.upcoming),
        const SizedBox(height: 14),
        MachinePanel(mi.miUsageSummary, [
          Text(mi.miRange),
          for (final item in data.machines)
            metric(mi.miPair(item.maintenance.machine.name, item.maintenance.machine.code),
                duration(item.usage.totalUsage)),
        ]),
      ]);
    })),
  );
}

class _Row extends StatelessWidget {
  const _Row(this.controller, this.item);
  final MachineController controller;
  final MachineEconomicAnalysis item;
  @override
  Widget build(BuildContext context) {
    final machine = item.maintenance.machine;
    final planned = item.maintenance.nextPlannedAt;
    final suggested = item.maintenance.recommendedAt;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(mi.miPair(machine.name, machine.code)),
      subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(mi.miPair(machine.area, status(machine.status))),
        RiskBadge(item.risk.score),
        if (planned != null) Text(mi.miPair(mi.miPlanned, date(planned))),
        if (suggested != null && suggested != planned)
          Text(mi.miPair(mi.miSuggest, date(suggested))),
      ]),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => pushMachine(context, MachineDetailPage(controller, item.machineId)),
    );
  }
}

class _Inventory extends StatefulWidget {
  const _Inventory(this.controller, this.data);
  final MachineController controller;
  final GymMachineEconomicSummary data;
  @override
  State<_Inventory> createState() => _InventoryState();
}

class _InventoryState extends State<_Inventory> {
  final query = ValueNotifier<String>('');
  final filter = ValueNotifier<int>(0);
  final sort = ValueNotifier<int>(0);
  @override
  void dispose() {
    query.dispose(); filter.dispose(); sort.dispose(); super.dispose();
  }

  @override
  Widget build(BuildContext context) => MachinePanel(mi.miMachines, [
    TextField(onChanged: (text) => query.value = text.trim().toLowerCase(),
      decoration: InputDecoration(prefixIcon: const Icon(Icons.search), hintText: mi.miSearch)),
    ListenableBuilder(listenable: Listenable.merge([query, filter, sort]), builder: (_, _) {
      final rows = widget.data.machines.where((m) {
        final machine = m.maintenance.machine;
        if (![machine.name, machine.code, machine.area].any((v) =>
            v.toLowerCase().contains(query.value))) {
          return false;
        }
        return switch (filter.value) {
          0 => true,
          1 => machine.isActive,
          2 => machine.isFaulty,
          3 => machine.isUnderMaintenance,
          4 => widget.data.risk.priority.contains(m.risk),
          _ => m.risk.score.level == MachineRiskLevel.insufficient,
        };
      }).toList()..sort((a, b) => switch (sort.value) {
        1 => a.maintenance.machine.name.compareTo(b.maintenance.machine.name),
        2 => (b.usage.totalUsage?.inSeconds ?? -1).compareTo(a.usage.totalUsage?.inSeconds ?? -1),
        _ => (b.risk.score.value ?? -1).compareTo(a.risk.score.value ?? -1),
      });
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        choices(List.generate(mi.miFilters.length, (i) => i), filter.value,
            (v) => filter.value = v, (v) => mi.miFilters[v]),
        DropdownButton<int>(
          isExpanded: true, value: sort.value,
          items: [for (var i = 0; i < mi.miSorts.length; i++)
            DropdownMenuItem(value: i, child: Text(mi.miPair(mi.miSort, mi.miSorts[i]),
                overflow: TextOverflow.ellipsis))],
          onChanged: (v) => sort.value = v ?? 0,
        ),
        if (rows.isEmpty) Text(mi.miNoMatch),
        for (final item in rows) _Row(widget.controller, item),
      ]);
    }),
  ]);
}
