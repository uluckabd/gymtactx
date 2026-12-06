import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';

import '../../../product/language/app_strings.dart';
import '../model/smart_progress_analysis.dart';

class SmartProgressCard extends StatelessWidget {
  const SmartProgressCard({
    super.key,
    required this.analysis,
    this.isDemo = false,
  });

  final SmartProgressAnalysis? analysis;
  final bool isDemo;

  final AppStrings _strings = const AppStrings();

  final double _cardPadding = 16;

  bool get _hasAnalysisData {
    final SmartProgressAnalysis? data = analysis;

    return data != null &&
        data.hasEnoughData &&
        data.progressPoints.length >= 2;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(_cardPadding),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          const SizedBox(height: 20),

          if (_hasAnalysisData)
            _buildAnalysisContent(context, analysis!)
          else
            _buildEmptyState(context),

          if (isDemo) ...[
            const SizedBox(height: 16),
            _buildDemoInformation(context),
          ],
        ],
      ),
    );
  }

  // Kart başlığı

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.psychology_outlined,
          size: 30,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _strings.smartProgressAnalysis,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _strings.analysisPeriodLabel(),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Icon(
          Icons.auto_awesome_rounded,
          size: 20,
          color: theme.colorScheme.primary,
        ),
      ],
    );
  }

  // Analiz içeriği

  Widget _buildAnalysisContent(
    BuildContext context,
    SmartProgressAnalysis data,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildMetricHeader(context, data),
        const SizedBox(height: 24),
        _SmartProgressChart(
          data: data,
          lineColor: _getChangeColor(context, data),
        ),

        if (data.insights.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Divider(),
          const SizedBox(height: 12),
          _buildInsightsList(data.insights),
        ],
      ],
    );
  }

  // Performans değişimi

  Widget _buildMetricHeader(BuildContext context, SmartProgressAnalysis data) {
    final theme = Theme.of(context);
    final Color changeColor = _getChangeColor(context, data);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);
    final percentageStyle = theme.textTheme.displaySmall?.copyWith(
      fontWeight: FontWeight.bold,
      color: changeColor,
    );

    final trendIcon = _getTrendIcon(data);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          data.metricName,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),

        const SizedBox(height: 8),

        Row(
          children: [
            Expanded(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(
                  begin: areAnimationsDisabled ? data.changePercentage : 0,
                  end: data.changePercentage,
                ),
                duration: areAnimationsDisabled
                    ? Duration.zero
                    : AppAnimationDuration.progress,
                curve: AppAnimationCurve.entrance,
                builder: (context, value, child) {
                  return Text(_formatPercentage(value), style: percentageStyle);
                },
              ),
            ),

            AnimatedSwitcher(
              duration: areAnimationsDisabled
                  ? Duration.zero
                  : AppAnimationDuration.normal,
              child: Icon(
                trendIcon,
                key: ValueKey(trendIcon),
                color: changeColor,
                size: 34,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Yapay zekâ değerlendirmeleri

  Widget _buildInsightsList(List<ProgressInsight> insights) {
    final double listHeight = (insights.length * 100.0)
        .clamp(100.0, 300.0)
        .toDouble();

    return SizedBox(
      height: listHeight,
      child: ListView.builder(
        primary: false,
        padding: EdgeInsets.zero,
        itemCount: insights.length,
        itemBuilder: (context, index) {
          final int delayIndex = index > 2 ? 2 : index;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * delayIndex,
              child: _ProgressInsightItem(insight: insights[index]),
            ),
          );
        },
      ),
    );
  }

  // Yeterli veri bulunmadığında

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.insights_rounded,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              _strings.insufficientAnalysisData,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Demo veri bilgisi

  Widget _buildDemoInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 15,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            _strings.progressAnalysisDemoData,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  // Performans değişim rengi

  Color _getChangeColor(BuildContext context, SmartProgressAnalysis data) {
    final theme = Theme.of(context);

    if (data.isPositive) {
      return theme.colorScheme.primary;
    }

    if (data.isNegative) {
      return theme.colorScheme.error;
    }

    return theme.colorScheme.onSurfaceVariant;
  }

  IconData _getTrendIcon(SmartProgressAnalysis data) {
    if (data.isPositive) {
      return Icons.trending_up_rounded;
    }

    if (data.isNegative) {
      return Icons.trending_down_rounded;
    }

    return Icons.trending_flat_rounded;
  }

  String _formatPercentage(double value) =>
      _strings.formatPercentage(value, showPositiveSign: true);
}

// Yapay zekâ değerlendirme satırı

class _SmartProgressChart extends StatefulWidget {
  const _SmartProgressChart({required this.data, required this.lineColor});

  final SmartProgressAnalysis data;
  final Color lineColor;

  @override
  State<_SmartProgressChart> createState() => _SmartProgressChartState();
}

class _SmartProgressChartState extends State<_SmartProgressChart> {
  static const double _chartHeight = 190;

  List<ProgressDataPoint> _input = const [];
  late List<ProgressDataPoint> _points;
  late List<FlSpot> _spots;
  late double _minY;
  late double _maxY;

  @override
  void initState() {
    super.initState();
    _prepareSeries();
  }

  @override
  void didUpdateWidget(covariant _SmartProgressChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    _prepareSeries();
  }

  void _prepareSeries() {
    final input = widget.data.progressPoints;
    if (listEquals(_input, input)) return;

    _input = List.of(input);
    _points = [..._input]..sort((a, b) => a.date.compareTo(b.date));
    final points = _points;
    final double minValue = points
        .map((point) => point.value)
        .reduce((a, b) => a < b ? a : b);

    final double maxValue = points
        .map((point) => point.value)
        .reduce((a, b) => a > b ? a : b);

    final double range = maxValue - minValue;

    final double chartPadding = range == 0 ? 5 : range * 0.20;

    _minY = minValue - chartPadding;
    _maxY = maxValue + chartPadding;
    _spots = [
      for (final (index, point) in points.indexed)
        FlSpot(index.toDouble(), point.value),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final points = _points;
    final lineColor = widget.lineColor;
    final interval = (_maxY - _minY) / 4;

    return SizedBox(
      height: _chartHeight,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: (points.length - 1).toDouble(),
          minY: _minY,
          maxY: _maxY,

          // Kenarlıklar
          borderData: FlBorderData(show: false),

          // Arka plan çizgileri
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: interval,
            getDrawingHorizontalLine: (value) {
              return FlLine(
                color: theme.colorScheme.outline.withValues(alpha: 0.45),
                strokeWidth: 1,
                dashArray: [4, 4],
              );
            },
          ),

          // Eksen başlıkları
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 42,
                interval: interval,
                getTitlesWidget: (value, meta) {
                  return _buildLeftTitle(context, value);
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 30,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  return _buildBottomTitle(context, value, points);
                },
              ),
            ),
          ),

          // Grafik verileri
          lineBarsData: [
            LineChartBarData(
              spots: _spots,
              isCurved: false,
              color: lineColor,
              barWidth: 3,
              isStrokeCapRound: true,

              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, percent, barData, index) {
                  return FlDotCirclePainter(
                    radius: 4,
                    color: lineColor,
                    strokeWidth: 2,
                    strokeColor: theme.colorScheme.surface,
                  );
                },
              ),

              belowBarData: BarAreaData(
                show: true,
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    lineColor.withValues(alpha: 0.22),
                    lineColor.withValues(alpha: 0),
                  ],
                ),
              ),
            ),
          ],

          // Dokunma özelliği
          lineTouchData: _buildTouchData(context, widget.data, points),
        ),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppAnimationDuration.chart,
        curve: AppAnimationCurve.entrance,
      ),
    );
  }

  // Sol eksen

  Widget _buildLeftTitle(BuildContext context, double value) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Text(
        _formatNumber(value),
        textAlign: TextAlign.right,
        style: theme.textTheme.labelSmall?.copyWith(
          fontSize: 10,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  // Alt eksen

  Widget _buildBottomTitle(
    BuildContext context,
    double value,
    List<ProgressDataPoint> points,
  ) {
    final int index = value.toInt();

    if (value != index || index < 0 || index >= points.length) {
      return const SizedBox.shrink();
    }

    // Veri sayısı arttığında başlıklar üst üste gelmesin.

    final int step = (points.length / 4).ceil();

    if (index % step != 0 && index != points.length - 1) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        _formatDate(points[index].date),
        style: theme.textTheme.labelSmall?.copyWith(
          fontSize: 9,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  // Grafik üzerindeki bilgi kutusu

  LineTouchData _buildTouchData(
    BuildContext context,
    SmartProgressAnalysis data,
    List<ProgressDataPoint> points,
  ) {
    final theme = Theme.of(context);

    return LineTouchData(
      enabled: true,
      touchTooltipData: LineTouchTooltipData(
        fitInsideHorizontally: true,
        fitInsideVertically: true,
        getTooltipColor: (_) => theme.colorScheme.inverseSurface,
        getTooltipItems: (touchedSpots) {
          return touchedSpots.map((spot) {
            final int index = spot.x.toInt();

            if (index < 0 || index >= points.length) {
              return null;
            }

            final ProgressDataPoint point = points[index];

            return LineTooltipItem(
              '${_formatDate(point.date)}\n'
              '${_formatNumber(point.value)} '
              '${data.metricUnit}',
              TextStyle(
                color: theme.colorScheme.onInverseSurface,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            );
          }).toList();
        },
      ),
    );
  }
}

String _formatNumber(double value) => const AppStrings().formatNumber(value);

String _formatDate(DateTime date) => const AppStrings().numericShortDate(date);

class _ProgressInsightItem extends StatelessWidget {
  const _ProgressInsightItem({required this.insight});

  final ProgressInsight insight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final Color insightColor = _getInsightColor(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: insightColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(_insightIcon, color: insightColor, size: 21),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                insight.title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: insightColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                insight.description,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData get _insightIcon {
    switch (insight.type) {
      case ProgressInsightType.positive:
        return Icons.trending_up_rounded;

      case ProgressInsightType.warning:
        return Icons.warning_amber_rounded;

      case ProgressInsightType.neutral:
        return Icons.info_outline_rounded;
    }
  }

  Color _getInsightColor(BuildContext context) {
    final theme = Theme.of(context);

    final bool isDark = theme.brightness == Brightness.dark;

    switch (insight.type) {
      case ProgressInsightType.positive:
        return isDark ? Colors.lightGreen : Colors.green.shade800;

      case ProgressInsightType.warning:
        return isDark ? Colors.amber : Colors.orange.shade900;

      case ProgressInsightType.neutral:
        return theme.colorScheme.primary;
    }
  }
}
