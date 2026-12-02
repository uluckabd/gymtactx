import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../data/statistics_mock_data.dart';
import '../model/statistics_period.dart';
import '../model/workout_statistics.dart';
import 'frequent_exercises_card.dart';
import 'muscle_distribution_card.dart';
import 'statistics_summary_card.dart';
import 'workout_analysis_chart.dart';

class StatisticsOverview extends StatefulWidget {
  const StatisticsOverview({super.key});

  @override
  State<StatisticsOverview> createState() => _StatisticsOverviewState();
}

class _StatisticsOverviewState extends State<StatisticsOverview>
    with AutomaticKeepAliveClientMixin {
  final _strings = const AppStrings();
  final _mockData = const StatisticsMockData();

  final double _padding = 16;
  final double _sectionSpacing = 24;
  final double _itemSpacing = 12;

  StatisticsPeriod _selectedPeriod = StatisticsPeriod.weekly;

  WorkoutStatistics get _statistics => _mockData.getStatistics(_selectedPeriod);

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(_padding, _padding, _padding, _padding + 50),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          SizedBox(height: _sectionSpacing),
          _buildSummaryCards(),
          SizedBox(height: _sectionSpacing),
          WorkoutAnalysisChart(
            points: _mockData.getChartPoints(_selectedPeriod),
            statistics: _statistics,
          ),
          SizedBox(height: _sectionSpacing),
          MuscleDistributionCard(
            statistics: _mockData.getMuscleStatistics(_selectedPeriod),
          ),
          SizedBox(height: _sectionSpacing),
          FrequentExercisesCard(
            exercises: _mockData.getFrequentExercises(_selectedPeriod),
          ),
        ],
      ),
    );
  }

  // Başlık ve tarih filtresi

  Widget _buildHeader() {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _strings.yourPerformance,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _strings.statisticsDescription,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        _buildPeriodSelector(),
      ],
    );
  }

  Widget _buildPeriodSelector() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<StatisticsPeriod>(
          value: _selectedPeriod,
          dropdownColor: theme.colorScheme.surface,
          icon: Icon(
            Icons.keyboard_arrow_down,
            color: theme.colorScheme.primary,
          ),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface,
          ),
          items: StatisticsPeriod.values.map((period) {
            return DropdownMenuItem<StatisticsPeriod>(
              value: period,
              child: Text(period.title),
            );
          }).toList(),
          onChanged: _handlePeriodChanged,
        ),
      ),
    );
  }

  void _handlePeriodChanged(StatisticsPeriod? period) {
    if (period == null || period == _selectedPeriod) {
      return;
    }

    setState(() {
      _selectedPeriod = period;
    });
  }

  // Genel istatistik kartları

  Widget _buildSummaryCards() {
    final statistics = _statistics;

    return GridView(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: _itemSpacing,
        mainAxisSpacing: _itemSpacing,
        mainAxisExtent: 136,
      ),
      children: [
        StatisticsSummaryCard(
          icon: Icons.fitness_center,
          title: _strings.totalWorkouts,
          value: _formatNumber(statistics.workoutCount),
        ),
        StatisticsSummaryCard(
          icon: Icons.timer_outlined,
          title: _strings.totalWorkoutDuration,
          value: _formatDuration(statistics.totalDuration),
        ),
        StatisticsSummaryCard(
          icon: Icons.monitor_weight_outlined,
          title: _strings.totalVolume,
          value:
              '${_formatNumber(statistics.totalVolume)} '
              '${_strings.kilogram}',
        ),
        StatisticsSummaryCard(
          icon: Icons.layers_outlined,
          title: _strings.completedSets,
          value: _formatNumber(statistics.completedSetCount),
        ),
        StatisticsSummaryCard(
          icon: Icons.repeat,
          title: _strings.totalRepetitions,
          value: _formatNumber(statistics.totalRepetitions),
        ),
        StatisticsSummaryCard(
          icon: Icons.access_time,
          title: _strings.averageWorkoutDuration,
          value: _formatDuration(statistics.averageWorkoutDuration),
        ),
      ],
    );
  }

  // Değer formatlama işlemleri

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);

    if (hours == 0) {
      return '$minutes ${_strings.minute}';
    }

    if (minutes == 0) {
      return '$hours ${_strings.hour}';
    }

    return '$hours ${_strings.hour} '
        '$minutes ${_strings.minute}';
  }

  String _formatNumber(num value) {
    final text = value.round().toString();

    return text.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );
  }
}
