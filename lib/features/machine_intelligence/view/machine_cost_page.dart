import 'package:flutter/material.dart';
import '../controller/machine_controller.dart';
import '../model/gym_machine_economic_summary.dart';
import '../model/machine_cost_analysis.dart';
import '../model/machine_risk_assessment.dart';
import '../widget/machine_bars.dart';
import '../widget/machine_widgets.dart';

class MachineCostPage extends StatelessWidget {
  const MachineCostPage(this.controller, this.id, {super.key});
  final MachineController controller;
  final String id;

  @override
  Widget build(BuildContext context) => MachinePage(controller, id, mi.miCosts, (item) {
    final data = controller.summary!;
    final type = item.profile?.machineType;
    return [
      MachinePanel(mi.miOverview, [
        Text(mi.miPerformance[item.performance.index]),
        metric(mi.miAvailability, percent(item.availability)),
        metric(mi.miDown, duration(item.faults.downtime.total)),
        if (item.costs.missingCosts) Text(mi.miUnknownCosts),
        if (item.costs.currencies.isEmpty) Text(mi.miMissing),
      ]),
      for (final cost in item.costs.currencies.values) ...[
        MachinePanel(mi.miPair(mi.miActual, cost.currency), [
          metric(mi.miPrice, money(cost.total, cost.currency)),
          metric(mi.miParts, money(cost.parts, cost.currency)),
          Text(mi.miRange),
          metric(mi.miPerHour, money(cost.perHour, cost.currency)),
          metric(mi.miPerUse, money(cost.perSession, cost.currency)),
        ], icon: Icons.receipt_long_outlined),
        MachineBars(mi.miPair(mi.miCostTrend, cost.currency), [
          for (final p in cost.monthly) (date(p.period.start), p.recorded),
        ], format: (v) => money(v.toDouble(), cost.currency)),
        MachineBars(mi.miPair(mi.miDistribution, cost.currency), [
          for (final e in cost.byType.entries) (mi.miTypes[e.key.index], e.value),
        ], format: (v) => money(v.toDouble(), cost.currency)),
        _Projection(cost),
        MachinePanel(mi.miPair(mi.miPeers, cost.currency), [
          if (type == null ||
              data.peers(MachineComparison.costPerHour, currency: cost.currency)[type] == null)
            Text(mi.miNoPeers)
          else
            for (final peer in data.peers(MachineComparison.costPerHour, currency: cost.currency)[type]!)
              metric(controller.find(peer.machineId)!.maintenance.machine.code,
                  money(peer.value, cost.currency)),
        ]),
      ],
      MachinePanel(mi.miReview, [
        if (item.reasons.isEmpty) Text(mi.miMissing),
        for (final reason in item.reasons) Text(mi.miReasons[reason.index]),
        Text(mi.miReviewNote),
      ]),
    ];
  });
}

class _Projection extends StatelessWidget {
  const _Projection(this.cost);
  final CurrencyMaintenanceCosts cost;
  @override
  Widget build(BuildContext context) => MachinePanel(mi.miPair(mi.miProjection, cost.currency), [
    Text(mi.miForecastDisclaimer),
    for (final p in cost.scenarios.where((p) => p.scenario == RiskScenario.current))
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(mi.miDays(p.horizon.days), style: Theme.of(context).textTheme.titleSmall),
        metric(mi.miKnown, money(p.knownPlanned, cost.currency)),
        metric(mi.miProjected, money(p.projected, cost.currency)),
      ]),
    MachineBars(mi.miProjected, [
      for (final p in cost.scenarios.where((p) => p.scenario == RiskScenario.current))
        (mi.miDays(p.horizon.days), p.projected),
    ], estimate: true, format: (v) => money(v.toDouble(), cost.currency)),
  ]);
}
