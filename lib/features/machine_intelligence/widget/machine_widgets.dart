import 'package:flutter/material.dart';
import '../../../product/language/app_strings.dart';
import '../../../product/theme/app_card_decoration.dart';
import '../../../product/animation/app_page_transition.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../auth/session/app_session.dart';
import '../../gym_inventory/widget/gym_machine_status.dart';
import '../controller/machine_controller.dart';
import '../model/gym_machine_economic_summary.dart';
import '../model/machine_economic_analysis.dart';
import '../model/machine_risk_assessment.dart';

const mi = AppStrings();
String number(num? v) => v == null ? mi.miUnknown : mi.formatNumber(v, decimalPlaces: 1);
String percent(num? v) => v == null ? mi.miUnknown : mi.formatPercentage(v * 100, decimalPlaces: 1);
String date(DateTime? d) => d == null ? mi.miUnknown : mi.numericDate(d.toLocal());
String duration(Duration? d) => d == null ? mi.miUnknown :
    d.inMinutes.abs() < 60 ? mi.miMinutes(d.inSeconds / 60) : mi.miHours(d.inSeconds / 3600);
String money(double? v, String code) => v == null ? mi.miUnknown : mi.miMoney(v, code);
String status(GymMachineStatus s) => switch (s) {
  GymMachineStatus.active => mi.gymMachineActive,
  GymMachineStatus.faulty => mi.gymMachineFaulty,
  GymMachineStatus.underMaintenance => mi.gymMachineMaintenance,
};
void pushMachine(BuildContext context, Widget page) =>
    Navigator.of(context).push(AppPageTransition<void>(page: page));

class MachineChoice<T> extends StatefulWidget {
  const MachineChoice(this.initial, this.builder, {super.key});
  final T initial;
  final Widget Function(T, ValueChanged<T>) builder;
  @override
  State<MachineChoice<T>> createState() => _ChoiceState<T>();
}

class _ChoiceState<T> extends State<MachineChoice<T>> {
  late final value = ValueNotifier<T>(widget.initial);
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<T>(
    valueListenable: value,
    builder: (_, v, _) => widget.builder(v, (next) => value.value = next),
  );
  @override
  void dispose() { value.dispose(); super.dispose(); }
}

Widget choices<T>(Iterable<T> items, T selected, ValueChanged<T> select,
    String Function(T) label) => Wrap(spacing: 6, runSpacing: 4, children: [
  for (final item in items)
    ChoiceChip(label: Text(label(item)), selected: item == selected,
        showCheckmark: false, onSelected: (_) => select(item)),
]);

class MachinePanel extends StatelessWidget {
  const MachinePanel(this.title, this.children, {super.key, this.icon});
  final String title;
  final List<Widget> children;
  final IconData? icon;
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppCardDecoration.outlined(theme.colorScheme),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          if (icon != null) ...[Icon(icon, color: theme.colorScheme.primary), const SizedBox(width: 10)],
          Expanded(child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold))),
        ]),
        for (final child in children) Padding(
          padding: const EdgeInsets.only(top: 12), child: child,
        ),
      ]),
    );
  }
}

Widget metric(String label, String value) => Builder(builder: (context) =>
  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Expanded(flex: 3, child: Text(label)),
    const SizedBox(width: 8),
    Flexible(flex: 2, child: Align(alignment: Alignment.centerRight,
      child: Text(value, textAlign: TextAlign.end,
          style: Theme.of(context).textTheme.titleSmall))),
  ]));

Widget machineLink(BuildContext context, IconData icon, String title, Widget page) =>
    Card(margin: EdgeInsets.zero, clipBehavior: Clip.antiAlias, child: ListTile(
      leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
      title: Text(title), trailing: const Icon(Icons.chevron_right),
      onTap: () => pushMachine(context, page),
    ));

class RiskBadge extends StatelessWidget {
  const RiskBadge(this.score, {super.key});
  final MachineRiskScore score;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final level = score.level;
    final color = switch (level) {
      MachineRiskLevel.critical || MachineRiskLevel.high => colors.error,
      MachineRiskLevel.moderate => colors.tertiary,
      MachineRiskLevel.insufficient => colors.onSurfaceVariant,
      _ => colors.primary,
    };
    return Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
      Icon(switch (level) {
        MachineRiskLevel.insufficient => Icons.help_outline,
        MachineRiskLevel.low => Icons.trending_flat,
        MachineRiskLevel.moderate => Icons.trending_up,
        MachineRiskLevel.high => Icons.warning_amber,
        MachineRiskLevel.critical => Icons.report_outlined,
      }, color: color),
      Text(mi.miLevels[level.index], style: TextStyle(color: colors.onSurface, fontWeight: FontWeight.w700)),
      if (score.value != null) Text(mi.miPoints(score.value!)),
    ]);
  }
}

class MachineData extends StatelessWidget {
  const MachineData(this.controller, this.builder, {super.key});
  final MachineController controller;
  final Widget Function(GymMachineEconomicSummary) builder;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller.active
        ? Listenable.merge([controller, AppSession.shared]) : AppSession.shared,
    builder: (context, _) {
      if (!controller.active) return Center(child: Text(mi.miClosed));
      if (controller.failed) {
        return MachinePanel(mi.miError, [
          OutlinedButton(onPressed: controller.refresh, child: Text(mi.coachDashboardRetry)),
        ]);
      }
      final summary = controller.summary;
      if (summary == null) {
        return const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()));
      }
      if (summary.machines.isEmpty) return Center(child: Text(mi.gymInventoryEmpty));
      return builder(summary);
    },
  );
}

class MachinePage extends StatelessWidget {
  const MachinePage(this.controller, this.id, this.title, this.content, {super.key});
  final MachineController controller;
  final String id, title;
  final List<Widget> Function(MachineEconomicAnalysis) content;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title), actions: [
      IconButton(tooltip: mi.miRefresh, onPressed: controller.refresh, icon: const Icon(Icons.refresh)),
    ]),
    body: SafeArea(child: MachineData(controller, (summary) {
      final item = controller.find(id);
      if (item == null) return Center(child: Text(mi.miNoMatch));
      final machine = item.maintenance.machine;
      return ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(mi.miPair(machine.name, machine.code), style: Theme.of(context).textTheme.titleLarge),
          if (item.isDemo) Text(mi.miDemoInfo, style: Theme.of(context).textTheme.bodySmall),
          for (final child in content(item)) Padding(
            padding: const EdgeInsets.only(top: 14),
            child: MediaQuery.disableAnimationsOf(context) ? child : FadeSlideAnimation(child: child),
          ),
        ],
      );
    })),
  );
}
