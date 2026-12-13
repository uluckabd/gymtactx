import 'package:flutter/material.dart';
import '../controller/machine_controller.dart';
import '../model/machine_economic_analysis.dart';
import '../model/machine_risk_assessment.dart';
import '../widget/machine_risk_chart.dart';
import '../widget/machine_widgets.dart';

class MachineForecastPage extends StatelessWidget {
  const MachineForecastPage(this.controller, this.id, {super.key});
  final MachineController controller;
  final String id;
  @override
  Widget build(BuildContext context) => MachinePage(controller, id, mi.miForecast, (item) {
    final score = item.risk.score;
    final factors = score.factors.entries.where((f) => (f.value.points ?? 0) > 0)
        .toList()..sort((a, b) => b.value.points!.compareTo(a.value.points!));
    return [
      MachinePanel(mi.miRisk, [
        metric(mi.miQuality, mi.miQualityLabels[score.quality.index]),
        MachineRiskChart(item.forecast),
      ], icon: Icons.query_stats),
      machineLink(context, Icons.tune, mi.miSim, _SimulationPage(controller, id)),
      MachinePanel(mi.miFactors, [
        if (factors.isEmpty) Text(score.value == null ? mi.miMissing : mi.miCalm),
        for (final factor in factors)
          metric(mi.miFactor[factor.key.index], mi.miPoints(factor.value.points!)),
      ]),
      MachinePanel(mi.miActions, [
        for (final action in score.actions) Text(mi.miActionsList[action.index]),
      ]),
    ];
  });
}

class _SimulationPage extends StatelessWidget {
  const _SimulationPage(this.controller, this.id);
  final MachineController controller;
  final String id;
  @override
  Widget build(BuildContext context) => MachinePage(controller, id, mi.miSim, (item) => [
    _SimulationControls(controller, item, key: ObjectKey(item)),
  ]);
}

class _SimulationControls extends StatefulWidget {
  const _SimulationControls(this.controller, this.item, {super.key});
  final MachineController controller;
  final MachineEconomicAnalysis item;
  @override
  State<_SimulationControls> createState() => _SimulationState();
}

class _SimulationState extends State<_SimulationControls> {
  final intensity = ValueNotifier<int>(100);
  final delay = ValueNotifier<int>(7);
  late final now = widget.item.risk.asOf.toLocal();
  late final service = ValueNotifier<DateTime>(_initialDate());
  DateTime _initialDate() {
    final planned = widget.item.maintenance.nextPlannedAt;
    return planned != null && planned.isAfter(now) ? planned.toLocal() :
        now.add(const Duration(days: 5));
  }
  late final ValueNotifier<MachineRiskForecast> forecast;
  @override
  void initState() {
    super.initState();
    forecast = ValueNotifier(_run());
  }
  MachineRiskForecast _run() => widget.controller.simulate(
    widget.item, intensity.value, service.value, delay.value,
  );
  void _update() {
    if (mounted && identical(widget.controller.find(widget.item.machineId), widget.item)) {
      forecast.value = _run();
    }
  }

  @override
  Widget build(BuildContext context) => MachinePanel(mi.miSim, [
    Text(mi.miHypothetical),
    ValueListenableBuilder<int>(valueListenable: intensity, builder: (_, v, _) =>
      Column(children: [
        metric(mi.miIntensity, percent(v / 100)),
        Slider(value: v.toDouble(), min: 50, max: 150, divisions: 20,
          label: percent(v / 100), onChanged: (n) => intensity.value = n.round(),
          onChangeEnd: (_) => _update()),
      ])),
    ValueListenableBuilder<DateTime>(valueListenable: service, builder: (_, day, _) =>
      OutlinedButton.icon(icon: const Icon(Icons.calendar_month), onPressed: () async {
        final result = await showDatePicker(context: context, initialDate: day,
            firstDate: now, lastDate: DateTime(day.year + 1, 12, 31));
        if (!mounted || result == null) return;
        service.value = result.isBefore(now) ? now : result;
        _update();
      }, label: Text(mi.miPair(mi.miServiceDate, date(day))))),
    ValueListenableBuilder<int>(valueListenable: delay, builder: (_, v, _) =>
      Column(children: [
        metric(mi.miDelay, mi.miDays(v)),
        Slider(value: v.toDouble(), min: 1, max: 30, divisions: 29,
          label: mi.miDays(v), onChanged: (n) => delay.value = n.round(),
          onChangeEnd: (_) => _update()),
      ])),
    ValueListenableBuilder<MachineRiskForecast>(valueListenable: forecast,
        builder: (_, data, _) => MachineRiskChart(data, simulation: true)),
  ]);

  @override
  void dispose() {
    intensity.dispose(); delay.dispose(); service.dispose(); forecast.dispose();
    super.dispose();
  }
}
