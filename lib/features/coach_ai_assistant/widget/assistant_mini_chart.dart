import 'package:flutter/material.dart';
import '../../machine_intelligence/widget/machine_bars.dart';
import '../model/assistant_chat.dart';
import 'assistant_widgets.dart';

class AssistantMiniChart extends StatelessWidget {
  const AssistantMiniChart(this.message, {super.key});
  final AssistantChatMessage message;

  @override
  Widget build(BuildContext context) {
    final charts = <Widget>[];
    for (final series in message.series) {
      if (series.samples.where((s) => s.value != null).length < 2) continue;
      final title = switch (series.kind) {
        ChatTrend.strength => ca.miPair(ca.caTrend, series.unit),
        ChatTrend.risk => ca.caRiskTrend,
        ChatTrend.cost => ca.miPair(ca.miCostTrend, series.unit),
      };
      charts.add(MachineBars(ca.miPair(series.id, title), [
        for (final sample in series.samples)
          (ca.numericDate(sample.date.toLocal()), sample.value),
      ], estimate: series.kind == ChatTrend.risk));
    }
    if (message.query?.intent == ChatIntent.occupancy) {
      final days = <String, List<MachineBar>>{};
      for (final f in message.facts) {
        if (f.hour == null || f.value.metric != ChatMetric.forecast) continue;
        final day = int.tryParse(f.label ?? '');
        if (day == null || day < 1 || day > 7) continue;
        (days[ca.coachForecastWeekdays[day - 1]] ??= [])
            .add((ca.caHour(f.hour!), f.value.value));
      }
      for (final day in days.entries) {
        if (day.value.length > 1) {
          charts.add(MachineBars(ca.miPair(ca.caForecast, day.key), day.value,
              estimate: true, format: (value) => ca.formatPercentage(value)));
        }
      }
    }
    if (charts.isEmpty) return const SizedBox.shrink();
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      charts.first,
      if (charts.length > 1)
        ExpansionTile(title: Text(ca.miMore), children: charts.skip(1).toList()),
    ]);
  }
}
