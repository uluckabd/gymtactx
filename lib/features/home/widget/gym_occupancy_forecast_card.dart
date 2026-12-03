import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/language/app_strings.dart';
import '../model/gym_occupancy.dart';
import '../model/gym_occupancy_forecast.dart';

class GymOccupancyForecastCard extends StatefulWidget {
  const GymOccupancyForecastCard({
    super.key,
    required this.forecasts,
    this.isDemo = false,
  });

  final List<GymOccupancyForecast> forecasts;
  final bool isDemo;

  @override
  State<GymOccupancyForecastCard> createState() =>
      _GymOccupancyForecastCardState();
}

class _GymOccupancyForecastCardState extends State<GymOccupancyForecastCard> {
  final AppStrings _strings = const AppStrings();

  final double _chartHeight = 190;

  late int _selectedWeekday;

  static const List<String> _shortWeekdays = [
    'Pzt',
    'Sal',
    'Çar',
    'Per',
    'Cum',
    'Cmt',
    'Paz',
  ];

  static const List<String> _fullWeekdays = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];

  GymOccupancyForecast? get _selectedForecast {
    for (final forecast in widget.forecasts) {
      if (forecast.weekday == _selectedWeekday) {
        return forecast;
      }
    }

    return null;
  }

  @override
  void initState() {
    super.initState();

    _selectedWeekday = DateTime.now().weekday;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final GymOccupancyForecast? forecast = _selectedForecast;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 20),
          _buildWeekdaySelector(),
          const SizedBox(height: 24),

          if (forecast == null || forecast.hourlyForecasts.isEmpty)
            _buildEmptyState()
          else ...[
            _buildChart(forecast.hourlyForecasts),
            const SizedBox(height: 16),
            _buildChartLegend(),
            const SizedBox(height: 20),
            _buildSmartSuggestion(forecast),
          ],

          if (widget.isDemo) ...[
            const SizedBox(height: 14),
            _buildDemoInformation(),
          ],
        ],
      ),
    );
  }

  // Kart başlığı

  Widget _buildHeader() {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.psychology_outlined,
          color: theme.colorScheme.primary,
          size: 30,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _strings.occupancyForecast,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _strings.occupancyForecastDescription,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // Haftanın günleri

  Widget _buildWeekdaySelector() {
    return Row(
      children: List.generate(_shortWeekdays.length, (index) {
        final int weekday = index + 1;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index == 6 ? 0 : 4),
            child: _WeekdayButton(
              title: _shortWeekdays[index],
              isSelected: _selectedWeekday == weekday,
              onTap: () => _selectWeekday(weekday),
            ),
          ),
        );
      }),
    );
  }

  // Saatlik yoğunluk grafiği

  Widget _buildChart(List<HourlyOccupancyForecast> forecasts) {
    final List<HourlyOccupancyForecast> sortedForecasts = [...forecasts]
      ..sort((a, b) => a.hour.compareTo(b.hour));

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      height: _chartHeight,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: animationsDisabled ? 1.0 : 0.0, end: 1.0),
        duration: animationsDisabled
            ? Duration.zero
            : AppAnimationDuration.chart,
        curve: AppAnimationCurve.entrance,
        builder: (context, progress, child) {
          return _buildBarChart(
            sortedForecasts,
            progress: animationsDisabled ? 1.0 : progress,
            animationsDisabled: animationsDisabled,
          );
        },
      ),
    );
  }

  Widget _buildBarChart(
    List<HourlyOccupancyForecast> sortedForecasts, {
    required double progress,
    required bool animationsDisabled,
  }) {
    final theme = Theme.of(context);

    return BarChart(
      BarChartData(
        minY: 0,
        maxY: 100,
        alignment: BarChartAlignment.spaceAround,
        barGroups: _buildBarGroups(sortedForecasts, progress),

        // Grafik çizgileri
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 25,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: theme.colorScheme.outline.withValues(alpha: 0.45),
              strokeWidth: 1,
              dashArray: [4, 4],
            );
          },
        ),

        // Grafik kenarlıkları
        borderData: FlBorderData(show: false),

        // Grafik başlıkları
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
              interval: 25,
              reservedSize: 38,
              getTitlesWidget: _buildLeftTitle,
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              reservedSize: 30,
              getTitlesWidget: (value, meta) {
                return _buildBottomTitle(value, sortedForecasts);
              },
            ),
          ),
        ),

        // Sütuna dokunulduğunda
        barTouchData: _buildBarTouchData(sortedForecasts),
      ),
      duration: animationsDisabled || progress < 1.0
          ? Duration.zero
          : AppAnimationDuration.chart,
      curve: AppAnimationCurve.entrance,
    );
  }

  // Grafik sütunları

  List<BarChartGroupData> _buildBarGroups(
    List<HourlyOccupancyForecast> forecasts,
    double progress,
  ) {
    return List.generate(forecasts.length, (index) {
      final HourlyOccupancyForecast forecast = forecasts[index];

      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY:
                forecast.occupancyPercentage.clamp(0.0, 100.0).toDouble() *
                progress,
            width: 18,
            color: _getOccupancyColor(forecast.level),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(5)),
          ),
        ],
      );
    });
  }

  // Sol eksendeki yüzdeler

  Widget _buildLeftTitle(double value, TitleMeta meta) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(right: 5),
      child: Text(
        '%${value.toInt()}',
        textAlign: TextAlign.right,
        style: theme.textTheme.labelSmall?.copyWith(
          fontSize: 10,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  // Alt eksendeki saatler

  Widget _buildBottomTitle(
    double value,
    List<HourlyOccupancyForecast> forecasts,
  ) {
    final int index = value.toInt();

    if (value != index || index < 0 || index >= forecasts.length) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        forecasts[index].formattedHour,
        style: theme.textTheme.labelSmall?.copyWith(
          fontSize: 9,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  // Sütunlara dokunma özelliği

  BarTouchData _buildBarTouchData(List<HourlyOccupancyForecast> forecasts) {
    final theme = Theme.of(context);

    return BarTouchData(
      enabled: true,
      touchTooltipData: BarTouchTooltipData(
        fitInsideHorizontally: true,
        fitInsideVertically: true,
        getTooltipColor: (_) => theme.colorScheme.inverseSurface,
        getTooltipItem: (group, groupIndex, rod, rodIndex) {
          if (groupIndex < 0 || groupIndex >= forecasts.length) {
            return null;
          }

          final HourlyOccupancyForecast forecast = forecasts[groupIndex];

          final String peopleText = forecast.expectedPeople == null
              ? ''
              : '\n${forecast.expectedPeople} '
                    '${_strings.person}';

          return BarTooltipItem(
            '${forecast.formattedHour}\n'
            '%${forecast.occupancyPercentage.round()}'
            '$peopleText',
            TextStyle(
              color: theme.colorScheme.onInverseSurface,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          );
        },
      ),
    );
  }

  // Grafik renk açıklamaları

  Widget _buildChartLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _OccupancyLegendItem(
          title: _strings.quiet,
          color: _getOccupancyColor(GymOccupancyLevel.low),
        ),
        const SizedBox(width: 16),
        _OccupancyLegendItem(
          title: _strings.moderate,
          color: _getOccupancyColor(GymOccupancyLevel.medium),
        ),
        const SizedBox(width: 16),
        _OccupancyLegendItem(
          title: _strings.busy,
          color: _getOccupancyColor(GymOccupancyLevel.high),
        ),
      ],
    );
  }

  // Yapay zekâ önerisi

  Widget _buildSmartSuggestion(GymOccupancyForecast forecast) {
    final theme = Theme.of(context);

    final String? suggestion = _getSuggestion(forecast);

    if (suggestion == null) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.auto_awesome_rounded,
                color: theme.colorScheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _strings.smartSuggestion,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            suggestion,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  String? _getSuggestion(GymOccupancyForecast forecast) {
    // İleride yapay zekâ modelinden gelen öneri
    final String? aiSuggestion = forecast.suggestion;

    if (aiSuggestion != null && aiSuggestion.trim().isNotEmpty) {
      return aiSuggestion;
    }

    // Şimdilik en düşük yoğunluk değerinden
    // otomatik öneri oluşturuyoruz.
    final HourlyOccupancyForecast? quietestHour = forecast.quietestHour;

    if (quietestHour == null) return null;

    final String dayName = _fullWeekdays[forecast.weekday - 1];

    return '$dayName günü saat '
        '${quietestHour.formattedHour} '
        '${_strings.forecastSuggestionSuffix}';
  }

  // Veri bulunamadığında

  Widget _buildEmptyState() {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.bar_chart_rounded,
              size: 42,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              _strings.noOccupancyForecast,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDemoInformation() {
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
            _strings.forecastDemoData,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Color _getOccupancyColor(GymOccupancyLevel level) {
    final theme = Theme.of(context);

    final bool isDark = theme.brightness == Brightness.dark;

    switch (level) {
      case GymOccupancyLevel.low:
        return isDark ? Colors.lightGreen : Colors.green.shade800;

      case GymOccupancyLevel.medium:
        return isDark ? Colors.amber : Colors.orange.shade800;

      case GymOccupancyLevel.high:
        return theme.colorScheme.error;
    }
  }

  void _selectWeekday(int weekday) {
    if (_selectedWeekday == weekday) return;

    setState(() {
      _selectedWeekday = weekday;
    });
  }
}

// Gün seçme butonu

class _WeekdayButton extends StatelessWidget {
  const _WeekdayButton({
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          height: 40,
          decoration: BoxDecoration(
            color: isSelected
                ? theme.colorScheme.primary
                : theme.colorScheme.primary.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
            ),
          ),
          child: Center(
            child: Text(
              title,
              maxLines: 1,
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Yoğunluk renk açıklaması

class _OccupancyLegendItem extends StatelessWidget {
  const _OccupancyLegendItem({required this.title, required this.color});

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          title,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
