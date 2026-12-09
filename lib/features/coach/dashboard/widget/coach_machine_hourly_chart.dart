import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/dashboard/model/coach_machine_forecast.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class CoachMachineHourlyChart extends StatefulWidget {
  const CoachMachineHourlyChart({
    super.key,
    required this.forecast,
    required this.weekday,
  });

  final CoachMachineForecast forecast;
  final int weekday;

  @override
  State<CoachMachineHourlyChart> createState() =>
      _CoachMachineHourlyChartState();
}

class _CoachMachineHourlyChartState extends State<CoachMachineHourlyChart> {
  static const _strings = AppStrings();
  final _touchedIndex = ValueNotifier<int?>(null);

  @override
  void didUpdateWidget(covariant CoachMachineHourlyChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.forecast != widget.forecast ||
        oldWidget.weekday != widget.weekday) {
      _touchedIndex.value = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final hours = widget.forecast.getForecastsForDay(widget.weekday);
    if (hours.isEmpty) {
      return Center(child: Text(_strings.noOccupancyForecast));
    }

    final times = hours.keys.toList()..sort();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final bar = LineChartBarData(
      spots: [
        for (final (index, time) in times.indexed)
          FlSpot(index.toDouble(), hours[time]!),
      ],
      color: colors.primary,
      barWidth: 2,
    );
    final data = LineChartData(
      minX: -0.5,
      maxX: times.length - 0.5,
      minY: 0,
      maxY: 100,
      lineBarsData: [bar],
      borderData: FlBorderData(show: false),
      gridData: FlGridData(
        drawVerticalLine: false,
        horizontalInterval: 25,
        getDrawingHorizontalLine: (_) => FlLine(color: colors.outlineVariant),
      ),
      titlesData: _buildTitles(times, theme.textTheme.labelSmall),
      lineTouchData: LineTouchData(
        handleBuiltInTouches: false,
        touchCallback: (event, response) {
          if (event is FlTapUpEvent) {
            _touchedIndex.value =
                response?.lineBarSpots?.firstOrNull?.spotIndex;
          }
        },
        touchTooltipData: LineTouchTooltipData(
          getTooltipColor: (_) => colors.inverseSurface,
          fitInsideHorizontally: true,
          fitInsideVertically: true,
          getTooltipItems: (spots) => [
            for (final spot in spots)
              LineTooltipItem(
                _strings.forecastTooltip(times[spot.spotIndex], spot.y, null),
                TextStyle(color: colors.onInverseSurface),
              ),
          ],
        ),
      ),
    );

    return SizedBox(
      height: 200,
      child: ValueListenableBuilder<int?>(
        valueListenable: _touchedIndex,
        builder: (context, index, child) => LineChart(
          data.copyWith(
            showingTooltipIndicators: [
              if (index != null)
                ShowingTooltipIndicators([
                  LineBarSpot(bar, 0, bar.spots[index]),
                ]),
            ],
          ),
          duration: Duration.zero,
        ),
      ),
    );
  }

  FlTitlesData _buildTitles(List<String> times, TextStyle? style) {
    const hidden = AxisTitles();
    return FlTitlesData(
      topTitles: hidden,
      rightTitles: hidden,
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: 25,
          reservedSize: 40,
          getTitlesWidget: (value, meta) => SideTitleWidget(
            meta: meta,
            fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
            child: Text(_strings.formatPercentage(value), style: style),
          ),
        ),
      ),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: 1,
          minIncluded: false,
          maxIncluded: false,
          reservedSize: 28,
          getTitlesWidget: (value, meta) {
            final index = value.round();
            if (index < 0 || index >= times.length) {
              return const SizedBox.shrink();
            }
            final slotWidth = meta.parentAxisSize / times.length;
            final labelWidth = MediaQuery.textScalerOf(context).scale(38);
            final stride = (labelWidth / slotWidth).ceil().clamp(
              1,
              times.length,
            );
            if (index % stride != 0) return const SizedBox.shrink();
            return SideTitleWidget(
              meta: meta,
              fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
              child: Text(times[index], style: style),
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _touchedIndex.dispose();
    super.dispose();
  }
}
