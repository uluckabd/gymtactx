import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../model/exercise_chart_metric.dart';
import '../model/exercise_performance.dart';

class ExercisePerformanceChart extends StatefulWidget {
  const ExercisePerformanceChart({super.key, required this.performances});

  final List<ExercisePerformance> performances;

  @override
  State<ExercisePerformanceChart> createState() =>
      _ExercisePerformanceChartState();
}

class _ExercisePerformanceChartState extends State<ExercisePerformanceChart> {
  final _strings = const AppStrings();

  final double _padding = 16;
  final double _spacing = 16;
  final double _chartHeight = 220;

  ExerciseChartMetric _selectedMetric = ExerciseChartMetric.weight;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(_padding),
      decoration: _buildDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildTitle(),
          SizedBox(height: _spacing),
          _buildMetricSelector(),
          SizedBox(height: _spacing),
          _buildCurrentValue(),
          SizedBox(height: _spacing),
          _buildChart(),
        ],
      ),
    );
  }

  BoxDecoration _buildDecoration() {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: colorScheme.outline),
    );
  }

  Widget _buildTitle() {
    return Text(
      _strings.performanceChart,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }

  // Grafik türü seçimi

  Widget _buildMetricSelector() {
    return Row(
      children: ExerciseChartMetric.values.map((metric) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: _buildMetricButton(metric),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMetricButton(ExerciseChartMetric metric) {
    final theme = Theme.of(context);
    final isSelected = metric == _selectedMetric;

    return Material(
      color: isSelected
          ? theme.colorScheme.primary
          : theme.scaffoldBackgroundColor,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _handleMetricChanged(metric),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              metric.title,
              style: theme.textTheme.bodySmall?.copyWith(
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleMetricChanged(ExerciseChartMetric metric) {
    if (_selectedMetric == metric) {
      return;
    }

    setState(() {
      _selectedMetric = metric;
    });
  }

  // Son performans değeri

  Widget _buildCurrentValue() {
    final theme = Theme.of(context);

    final value = widget.performances.isEmpty
        ? null
        : _getValue(widget.performances.last);

    return Text(
      value == null
          ? '-'
          : '${_formatNumber(value)} '
                '${_selectedMetric.unit}',
      style: theme.textTheme.headlineSmall?.copyWith(
        color: theme.colorScheme.primary,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  double? _getValue(ExercisePerformance performance) {
    switch (_selectedMetric) {
      case ExerciseChartMetric.weight:
        return performance.maximumWeight;

      case ExerciseChartMetric.volume:
        return performance.totalVolume;

      case ExerciseChartMetric.repetitions:
        return performance.totalRepetitions.toDouble();

      case ExerciseChartMetric.oneRepMax:
        return performance.estimatedOneRepMax;
    }
  }

  // Grafik oluşturma

  Widget _buildChart() {
    if (widget.performances.isEmpty ||
        widget.performances.every((item) => _getValue(item) == null)) {
      return _buildEmptyState();
    }

    return SizedBox(
      height: _chartHeight,
      child: LineChart(
        LineChartData(
          minX: -0.25,
          maxX: widget.performances.length == 1
              ? 1
              : widget.performances.length - 0.75,
          minY: 0,
          maxY: _maxY,
          lineBarsData: [_buildLineBar()],
          titlesData: _buildTitles(),
          gridData: _buildGrid(),
          borderData: FlBorderData(show: false),
          lineTouchData: _buildTouchData(),
        ),
        duration: const Duration(milliseconds: 250),
      ),
    );
  }

  List<FlSpot> _buildSpots() {
    return List.generate(widget.performances.length, (index) {
      final performance = widget.performances[index];
      final value = _getValue(performance);

      if (value == null) {
        return FlSpot.nullSpot;
      }

      return FlSpot(index.toDouble(), value);
    });
  }

  LineChartBarData _buildLineBar() {
    final colorScheme = Theme.of(context).colorScheme;

    return LineChartBarData(
      spots: _buildSpots(),
      isCurved: false,
      color: colorScheme.primary,
      barWidth: 3,
      isStrokeCapRound: true,
      dotData: _buildDotData(),
      belowBarData: BarAreaData(
        show: true,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            colorScheme.primary.withValues(alpha: 0.25),
            colorScheme.primary.withValues(alpha: 0.02),
          ],
        ),
      ),
    );
  }

  FlDotData _buildDotData() {
    final colorScheme = Theme.of(context).colorScheme;

    return FlDotData(
      show: true,
      getDotPainter: (spot, percentage, barData, index) {
        return FlDotCirclePainter(
          radius: 4,
          color: colorScheme.primary,
          strokeWidth: 2,
          strokeColor: colorScheme.surface,
        );
      },
    );
  }

  double get _maxY {
    final maximum = widget.performances.fold<double>(0, (current, performance) {
      return math.max(current, _getValue(performance) ?? 0);
    });

    return maximum > 0 ? maximum * 1.25 : 1;
  }

  // Grafik eksenleri

  FlTitlesData _buildTitles() {
    return FlTitlesData(
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 32,
          interval: 1,
          getTitlesWidget: _buildBottomTitle,
        ),
      ),
    );
  }

  Widget _buildBottomTitle(double value, TitleMeta meta) {
    final index = value.round();

    if (value != index.toDouble() ||
        index < 0 ||
        index >= widget.performances.length) {
      return const SizedBox.shrink();
    }

    final performance = widget.performances[index];

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(
        _formatShortDate(performance.date),
        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
      ),
    );
  }

  FlGridData _buildGrid() {
    final colorScheme = Theme.of(context).colorScheme;

    return FlGridData(
      show: true,
      drawVerticalLine: false,
      horizontalInterval: _maxY / 4,
      getDrawingHorizontalLine: (value) {
        return FlLine(
          color: colorScheme.outline,
          strokeWidth: 1,
          dashArray: [4, 4],
        );
      },
    );
  }

  // Grafik etkileşimi

  LineTouchData _buildTouchData() {
    final colorScheme = Theme.of(context).colorScheme;

    return LineTouchData(
      enabled: true,
      handleBuiltInTouches: true,
      touchTooltipData: LineTouchTooltipData(
        getTooltipColor: (spot) {
          return colorScheme.primary;
        },
        fitInsideHorizontally: true,
        fitInsideVertically: true,
        getTooltipItems: (spots) {
          return spots.map((spot) {
            final index = spot.x.toInt();

            final performance = widget.performances[index];

            return LineTooltipItem(
              '${_formatFullDate(performance.date)}\n'
              '${_formatNumber(spot.y)} '
              '${_selectedMetric.unit}',
              TextStyle(
                color: colorScheme.onPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            );
          }).toList();
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return SizedBox(
      height: _chartHeight,
      child: Center(
        child: Text(_strings.noStatistics, textAlign: TextAlign.center),
      ),
    );
  }

  // Formatlama işlemleri

  String _formatShortDate(DateTime date) {
    final month = _strings.monthNames[date.month - 1];

    return month.length > 3 ? month.substring(0, 3) : month;
  }

  String _formatFullDate(DateTime date) {
    return '${date.day} '
        '${_strings.monthNames[date.month - 1]} '
        '${date.year}';
  }

  String _formatNumber(double value) {
    final text = value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);

    return text.replaceAll('.', ',');
  }
}
