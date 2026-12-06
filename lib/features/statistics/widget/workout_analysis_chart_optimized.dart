import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../model/workout_chart_metric.dart';
import '../model/workout_chart_point.dart';
import '../model/workout_statistics.dart';

class WorkoutAnalysisChart extends StatefulWidget {
  const WorkoutAnalysisChart({
    super.key,
    required this.points,
    required this.statistics,
  });

  final List<WorkoutChartPoint> points;
  final WorkoutStatistics statistics;

  @override
  State<WorkoutAnalysisChart> createState() => _WorkoutAnalysisChartState();
}

class _WorkoutAnalysisChartState extends State<WorkoutAnalysisChart> {
  final _strings = const AppStrings();
  static final RegExp _numberPattern = RegExp(r'\B(?=(\d{3})+(?!\d))');

  final double _padding = 16;
  final double _spacing = 16;
  final double _chartHeight = 210;

  WorkoutChartMetric _selectedMetric = WorkoutChartMetric.volume;

  final Map<WorkoutChartMetric, _ChartSeries> _seriesCache = {};
  BarChartData? _cachedChartData;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cachedChartData = null;
  }

  @override
  void didUpdateWidget(covariant WorkoutAnalysisChart oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!identical(oldWidget.points, widget.points)) {
      _seriesCache.clear();
      _cachedChartData = null;
    }
  }

  _ChartSeries get _chartSeries {
    return _seriesCache.putIfAbsent(_selectedMetric, () {
      final values = <double>[];
      double maximum = 0;
      bool hasData = false;

      for (final point in widget.points) {
        final value = _getValue(point);
        values.add(value);
        maximum = math.max(maximum, value);
        if (value != 0) hasData = true;
      }

      return _ChartSeries(
        values: values,
        maxY: maximum > 0 ? maximum * 1.25 : 1.0,
        hasData: hasData,
      );
    });
  }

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
          _buildTotalValue(),
          _buildPeriodComparison(),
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
      _strings.workoutAnalysis,
      style: Theme.of(context).textTheme.titleMedium,
    );
  }

  // Grafik türü seçimi

  Widget _buildMetricSelector() {
    return Row(
      children: WorkoutChartMetric.values.map((metric) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: _buildMetricButton(metric),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildMetricButton(WorkoutChartMetric metric) {
    final theme = Theme.of(context);
    final bool isSelected = metric == _selectedMetric;

    final Duration duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppAnimationDuration.navigation;

    return ScaleTapAnimation(
      pressedScale: 0.95,
      child: Material(
        color: isSelected
            ? theme.colorScheme.primary
            : theme.scaffoldBackgroundColor,
        animationDuration: duration,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _handleMetricChanged(metric),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: AnimatedDefaultTextStyle(
                duration: duration,
                curve: AppAnimationCurve.standard,
                style: (theme.textTheme.bodySmall ?? const TextStyle())
                    .copyWith(
                      color: isSelected
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                child: Text(metric.title, textAlign: TextAlign.center),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleMetricChanged(WorkoutChartMetric metric) {
    if (_selectedMetric == metric) {
      return;
    }

    setState(() {
      _selectedMetric = metric;
      _cachedChartData = null;
    });
  }

  // Toplam değer

  Widget _buildTotalValue() {
    final theme = Theme.of(context);
    final style = theme.textTheme.headlineSmall?.copyWith(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.bold,
    );

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    final totalValue = _totalValue;

    return TweenAnimationBuilder<double>(
      key: ValueKey(_selectedMetric),
      tween: Tween<double>(
        begin: animationsDisabled ? totalValue : 0,
        end: totalValue,
      ),
      duration: animationsDisabled
          ? Duration.zero
          : AppAnimationDuration.progress,
      curve: AppAnimationCurve.entrance,
      builder: (context, value, child) {
        return Text(
          '${_formatNumber(value)} '
          '${_selectedMetric.unit}',
          style: style,
        );
      },
    );
  }

  double get _totalValue {
    final statistics = widget.statistics;

    switch (_selectedMetric) {
      case WorkoutChartMetric.volume:
        return statistics.totalVolume;

      case WorkoutChartMetric.sets:
        return statistics.completedSetCount.toDouble();

      case WorkoutChartMetric.repetitions:
        return statistics.totalRepetitions.toDouble();

      case WorkoutChartMetric.duration:
        return statistics.totalDuration.inMinutes.toDouble();
    }
  }

  // Önceki dönem karşılaştırması

  Widget _buildPeriodComparison() {
    final percentage = widget.statistics.volumeChangePercentage;

    if (_selectedMetric != WorkoutChartMetric.volume || percentage == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(
          begin: animationsDisabled ? percentage : 0,
          end: percentage,
        ),
        duration: animationsDisabled
            ? Duration.zero
            : AppAnimationDuration.progress,
        curve: AppAnimationCurve.entrance,
        builder: (context, value, child) {
          final bool isPositive = value >= 0;

          final Color color = isPositive
              ? theme.colorScheme.primary
              : theme.colorScheme.error;

          return Row(
            children: [
              Icon(
                isPositive ? Icons.trending_up : Icons.trending_down,
                size: 18,
                color: color,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '${_strings.previousPeriod}: '
                  '${isPositive ? '+' : ''}'
                  '${value.toStringAsFixed(1)}%',
                  style: theme.textTheme.bodySmall?.copyWith(color: color),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Sütun grafiği

  Widget _buildChart() {
    final series = _chartSeries;

    if (!series.hasData) {
      return SizedBox(
        height: _chartHeight,
        child: Center(
          child: Text(_strings.noStatistics, textAlign: TextAlign.center),
        ),
      );
    }

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      height: _chartHeight,
      child: BarChart(
        _cachedChartData ??= _buildChartData(series),
        duration: animationsDisabled
            ? Duration.zero
            : AppAnimationDuration.chart,
        curve: AppAnimationCurve.entrance,
      ),
    );
  }

  BarChartData _buildChartData(_ChartSeries series) {
    return BarChartData(
      minY: 0,
      maxY: series.maxY,
      alignment: BarChartAlignment.spaceAround,
      barGroups: _buildBarGroups(series.values),
      titlesData: _buildTitles(),
      gridData: _buildGrid(series.maxY),
      borderData: FlBorderData(show: false),
      barTouchData: _buildTouchData(),
    );
  }

  List<BarChartGroupData> _buildBarGroups(List<double> values) {
    final colorScheme = Theme.of(context).colorScheme;
    final barWidth = _barWidth;

    return List.generate(values.length, (index) {
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: values[index],
            color: colorScheme.primary,
            width: barWidth,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
          ),
        ],
      );
    });
  }

  double get _barWidth {
    if (widget.points.length > 8) {
      return 12;
    }

    if (widget.points.length > 4) {
      return 20;
    }

    return 28;
  }

  double _getValue(WorkoutChartPoint point) {
    switch (_selectedMetric) {
      case WorkoutChartMetric.volume:
        return point.volume;

      case WorkoutChartMetric.sets:
        return point.completedSets.toDouble();

      case WorkoutChartMetric.repetitions:
        return point.repetitions.toDouble();

      case WorkoutChartMetric.duration:
        return point.durationMinutes.toDouble();
    }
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
          reservedSize: 30,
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
        index >= widget.points.length) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text(
        widget.points[index].label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 10),
      ),
    );
  }

  FlGridData _buildGrid(double maxY) {
    final colorScheme = Theme.of(context).colorScheme;

    final gridLine = FlLine(
      color: colorScheme.outline,
      strokeWidth: 1,
      dashArray: const [4, 4],
    );

    return FlGridData(
      show: true,
      drawVerticalLine: false,
      horizontalInterval: maxY / 4,
      getDrawingHorizontalLine: (_) => gridLine,
    );
  }

  // Grafik etkileşimi

  BarTouchData _buildTouchData() {
    final colorScheme = Theme.of(context).colorScheme;
    final points = widget.points;
    final unit = _selectedMetric.unit;

    return BarTouchData(
      enabled: true,
      handleBuiltInTouches: true,
      touchTooltipData: BarTouchTooltipData(
        getTooltipColor: (group) {
          return colorScheme.primary;
        },
        fitInsideHorizontally: true,
        fitInsideVertically: true,
        getTooltipItem: (group, groupIndex, rod, rodIndex) {
          if (groupIndex < 0 || groupIndex >= points.length) {
            return null;
          }
          final point = points[groupIndex];

          return BarTooltipItem(
            '${point.label}\n'
            '${_formatNumber(rod.toY)} '
            '$unit',
            TextStyle(
              color: colorScheme.onPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          );
        },
      ),
    );
  }

  String _formatNumber(num value) {
    return value.round().toString().replaceAllMapped(
      _numberPattern,
      (match) => '.',
    );
  }
}

class _ChartSeries {
  const _ChartSeries({
    required this.values,
    required this.maxY,
    required this.hasData,
  });

  final List<double> values;
  final double maxY;
  final bool hasData;
}
