import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/scale_tap_animation.dart';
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

  final Map<ExerciseChartMetric, _PerformanceChartData> _metricCache = {};
  LineChartData? _cachedChartData;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cachedChartData = null;
  }

  _PerformanceChartData get _chartData => _metricCache.putIfAbsent(
    _selectedMetric,
    _prepareChartData,
  );

  @override
  void didUpdateWidget(covariant ExercisePerformanceChart oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!identical(oldWidget.performances, widget.performances)) {
      _metricCache.clear();
      _cachedChartData = null;
    }
  }

  _PerformanceChartData _prepareChartData() {
    final spots = <FlSpot>[];
    double maximum = 0;
    double? latestValue;
    bool hasData = false;

    for (var index = 0; index < widget.performances.length; index++) {
      final value = _getValue(widget.performances[index]);
      final validValue = value != null && value.isFinite ? value : null;
      latestValue = validValue;

      if (validValue == null) {
        spots.add(FlSpot.nullSpot);
        continue;
      }

      hasData = true;
      if (validValue > maximum) maximum = validValue;
      spots.add(FlSpot(index.toDouble(), validValue));
    }

    final upperBound = maximum * 1.25;
    return _PerformanceChartData(
      spots: List<FlSpot>.unmodifiable(spots),
      maxY: maximum > 0 && upperBound.isFinite
          ? upperBound
          : maximum > 0 ? maximum : 1.0,
      latestValue: latestValue,
      hasData: hasData,
    );
  }

  Duration _motionDuration(Duration duration) {
    return MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;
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
    final bool isSelected = metric == _selectedMetric;
    final Duration duration = _motionDuration(AppAnimationDuration.navigation);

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
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: AnimatedDefaultTextStyle(
                duration: duration,
                curve: AppAnimationCurve.standard,
                style: (theme.textTheme.bodySmall ?? const TextStyle()).copyWith(
                  color: isSelected
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
                child: Text(metric.title),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleMetricChanged(ExerciseChartMetric metric) {
    if (_selectedMetric == metric) return;

    setState(() {
      _selectedMetric = metric;
      _cachedChartData = null;
    });
  }

  // Son performans değeri

  Widget _buildCurrentValue() {
    final theme = Theme.of(context);
    final style = theme.textTheme.headlineSmall?.copyWith(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.bold,
    );
    final double? value = _chartData.latestValue;

    if (value == null) return Text('-', style: style);

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);
    if (animationsDisabled) {
      return Text(
        '${_formatNumber(value)} ${_selectedMetric.unit}',
        style: style,
      );
    }

    return TweenAnimationBuilder<double>(
      key: ValueKey(_selectedMetric),
      tween: Tween<double>(begin: 0, end: value),
      duration: AppAnimationDuration.progress,
      curve: AppAnimationCurve.entrance,
      builder: (context, animatedValue, child) {
        return Text(
          '${_formatNumber(animatedValue)} ${_selectedMetric.unit}',
          style: style,
        );
      },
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
    if (!_chartData.hasData) {
      return _buildEmptyState();
    }

    return SizedBox(
      height: _chartHeight,
      child: LineChart(
        _cachedChartData ??= _buildChartData(),
        // Farklı birimlerdeki değerleri birbirine karıştırma.
        key: ValueKey(_selectedMetric),
        duration: _motionDuration(AppAnimationDuration.chart),
        curve: AppAnimationCurve.entrance,
      ),
    );
  }

  LineChartData _buildChartData() {
    return LineChartData(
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
    );
  }

  LineChartBarData _buildLineBar() {
    final colorScheme = Theme.of(context).colorScheme;

    return LineChartBarData(
      spots: _chartData.spots,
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

  double get _maxY => _chartData.maxY;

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

    final gridLine = FlLine(
      color: colorScheme.outline,
      strokeWidth: 1,
      dashArray: const [4, 4],
    );

    return FlGridData(
      show: true,
      drawVerticalLine: false,
      horizontalInterval: _maxY / 4,
      getDrawingHorizontalLine: (_) => gridLine,
    );
  }

  // Grafik etkileşimi

  LineTouchData _buildTouchData() {
    final colorScheme = Theme.of(context).colorScheme;
    final performances = widget.performances;
    final String unit = _selectedMetric.unit;

    return LineTouchData(
      enabled: true,
      handleBuiltInTouches: true,
      touchTooltipData: LineTouchTooltipData(
        getTooltipColor: (spot) => colorScheme.primary,
        fitInsideHorizontally: true,
        fitInsideVertically: true,
        getTooltipItems: (spots) {
          return spots.map((spot) {
            if (!spot.x.isFinite || !spot.y.isFinite) return null;
            final int index = spot.x.round();
            if (index < 0 || index >= performances.length) return null;

            final performance = performances[index];

            return LineTooltipItem(
              '${_formatFullDate(performance.date)}\n'
              '${_formatNumber(spot.y)} $unit',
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

class _PerformanceChartData {
  const _PerformanceChartData({
    required this.spots,
    required this.maxY,
    required this.latestValue,
    required this.hasData,
  });

  final List<FlSpot> spots;
  final double maxY;
  final double? latestValue;
  final bool hasData;
}
