import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../model/athlete_plateau_analysis.dart';
import '../model/athlete_strength_forecast.dart';
import 'athlete_widgets.dart';

class AthleteChart extends StatefulWidget {
  const AthleteChart(this.points, {this.forecast, super.key});
  final List<PlateauObservation> points;
  final AthleteStrengthForecast? forecast;
  @override
  State<AthleteChart> createState() => _AthleteChartState();
}

class _AthleteChartState extends State<AthleteChart> {
  late List<PlateauObservation> data;
  late List<FlSpot> spots;
  late double Function(DateTime) position;
  late double low, high, boundary;
  final selected = ValueNotifier<int>(0);
  @override
  void initState() {
    super.initState();
    prepare();
  }

  @override
  void didUpdateWidget(AthleteChart old) {
    super.didUpdateWidget(old);
    if (old.points != widget.points || old.forecast != widget.forecast) {
      prepare();
    }
  }

  void prepare() {
    data = widget.points
        .where((p) => p.estimateKg.isFinite && p.estimateKg > 0)
        .toList();
    if (data.isEmpty) return;
    final f = widget.forecast;
    final projection = f?.projection;
    final end = projection == null ? data.last.date : f!.target;
    final span = end.difference(data.first.date).inMicroseconds;
    double x(DateTime t) =>
        span == 0 ? 0.5 : t.difference(data.first.date).inMicroseconds / span;
    position = x;
    boundary = projection == null ? 1 : x(f!.start);
    low = projection?.lowerKg ?? data.first.estimateKg;
    high = projection?.upperKg ?? data.first.estimateKg;
    spots = [];
    final stride = max(1, (data.length / 500).ceil());
    for (var i = 0; i < data.length; i++) {
      final p = data[i];
      low = min(low, p.estimateKg);
      high = max(high, p.estimateKg);
      if (i % stride == 0 || i == data.length - 1) {
        spots.add(FlSpot(x(p.date), p.estimateKg));
      }
    }
    final pad = max(1.0, (high - low) * 0.15);
    low = max(0, low - pad);
    high += pad;
    selected.value = data.length - 1;
  }

  void select(double x) {
    int l = 0, r = data.length - 1;
    while (l < r) {
      final mid = (l + r) ~/ 2;
      if (position(data[mid].date) < x) {
        l = mid + 1;
      } else {
        r = mid;
      }
    }
    if (l > 0 && x - position(data[l - 1].date) < position(data[l].date) - x) {
      l--;
    }
    selected.value = l;
  }

  @override
  void dispose() {
    selected.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return Text(labels.aiFew);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final p = widget.forecast?.projection;
    final projected = scheme.tertiary;
    LineChartBarData line(
      List<FlSpot> values,
      Color color, {
      bool dashed = false,
      bool hidden = false,
    }) => LineChartBarData(
      spots: values,
      color: color,
      barWidth: hidden ? 0 : 2.5,
      dashArray: dashed ? [6, 5] : null,
      dotData: FlDotData(
        show: !hidden && !dashed && values.length <= 24,
        getDotPainter: (_, _, _, _) => FlDotCirclePainter(
          radius: 3,
          color: color,
          strokeWidth: 1,
          strokeColor: scheme.surface,
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (p != null)
          Text(labels.aiForecastKey, style: theme.textTheme.bodySmall),
        const SizedBox(height: 12),
        Text(kg(high), style: theme.textTheme.labelSmall),
        SizedBox(
          height: 160,
          child: LayoutBuilder(
            builder: (context, size) => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => select(d.localPosition.dx / size.maxWidth),
              onHorizontalDragUpdate: (d) =>
                  select(d.localPosition.dx / size.maxWidth),
              child: IgnorePointer(
                child: ValueListenableBuilder<int>(
                  valueListenable: selected,
                  builder: (context, index, _) {
                    final selectedX = position(data[index].date);
                    return LineChart(
                      LineChartData(
                        minX: 0,
                        maxX: 1,
                        minY: low,
                        maxY: high,
                        lineTouchData: const LineTouchData(enabled: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        gridData: FlGridData(
                          drawVerticalLine: false,
                          horizontalInterval: (high - low) / 4,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: scheme.outlineVariant,
                            strokeWidth: 0.6,
                          ),
                        ),
                        extraLinesData: ExtraLinesData(
                          verticalLines: [
                            VerticalLine(
                              x: selectedX,
                              color: scheme.primary.withValues(alpha: 0.5),
                              strokeWidth: 1.4,
                            ),
                            if (p != null)
                              VerticalLine(
                                x: boundary,
                                color: scheme.onSurface,
                                strokeWidth: 1.5,
                                dashArray: [3, 3],
                              ),
                          ],
                        ),
                        lineBarsData: [
                          line(spots, scheme.primary),
                          if (p != null) ...[
                            line(
                              [
                                FlSpot(boundary, spots.last.y),
                                FlSpot(1, p.expectedKg),
                              ],
                              projected,
                              dashed: true,
                            ),
                            for (final bound in [p.lowerKg, p.upperKg])
                              line(
                                [
                                  FlSpot(boundary, spots.last.y),
                                  FlSpot(1, bound),
                                ],
                                projected.withValues(alpha: 0),
                                hidden: true,
                              ),
                          ],
                        ],
                        betweenBarsData: [
                          if (p != null)
                            BetweenBarsData(
                              fromIndex: 2,
                              toIndex: 3,
                              color: projected.withValues(alpha: 0.18),
                            ),
                        ],
                      ),
                      duration: Duration.zero,
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        Text(kg(low), style: theme.textTheme.labelSmall),
        stat(
          date(data.first.date),
          date(p == null ? data.last.date : widget.forecast!.target),
        ),
        const Divider(height: 24),
        ValueListenableBuilder<int>(
          valueListenable: selected,
          builder: (context, index, _) {
            final point = data[index];
            return Semantics(
              liveRegion: true,
              label: labels.aiChart,
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: labels.aiBack,
                        onPressed: index == 0 ? null : () => selected.value--,
                        icon: const Icon(Icons.chevron_left),
                      ),
                      Expanded(
                        child: Text(
                          date(point.date),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      IconButton(
                        tooltip: labels.aiNext,
                        onPressed: index == data.length - 1
                            ? null
                            : () => selected.value++,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
                  stat(labels.aiEstimated, kg(point.estimateKg)),
                  stat(labels.aiActual, '${kg(point.loadKg)} × ${point.reps}'),
                  stat(labels.aiSessions, point.sessionId),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
