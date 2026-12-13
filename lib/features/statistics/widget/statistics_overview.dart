import 'package:flutter/material.dart';
import '../../athlete_intelligence/view/athlete_intelligence_page.dart';
import '../../athlete_intelligence/widget/athlete_widgets.dart';
import 'package:gymtactx/features/statistics/widget/muscle_distribution_card.dart';
import 'package:gymtactx/features/statistics/widget/workout_analysis_chart.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../data/statistics_mock_data.dart';
import '../model/statistics_period.dart';
import '../model/workout_statistics.dart';
import 'frequent_exercises_card.dart';
import 'statistics_summary_card.dart';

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

  final Map<StatisticsPeriod, WorkoutStatistics> _statisticsCache = {};

  WorkoutStatistics get _statistics {
    return _statisticsCache.putIfAbsent(
      _selectedPeriod,
      () => _mockData.getStatistics(_selectedPeriod),
    );
  }

  late final _chartPointsCache = {
    for (final period in <StatisticsPeriod>[])
      period: _mockData.getChartPoints(period),
  };

  late final _muscleStatisticsCache = {
    for (final period in <StatisticsPeriod>[])
      period: _mockData.getMuscleStatistics(period),
  };

  late final _frequentExercisesCache = {
    for (final period in <StatisticsPeriod>[])
      period: _mockData.getFrequentExercises(period),
  };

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
          FadeSlideAnimation(child: _buildHeader()),

          SizedBox(height: _itemSpacing),
          AnalysisLink(_strings.aiTitle, _strings.aiIntro, Icons.insights,
            () => openPage(context, const AthleteIntelligencePage())),

          SizedBox(height: _sectionSpacing),

          _buildSummaryCards(),

          SizedBox(height: _sectionSpacing),

          FadeSlideAnimation(
            delay: const Duration(milliseconds: 400),
            child: WorkoutAnalysisChart(
              points: _chartPointsCache.putIfAbsent(
                _selectedPeriod,
                () => _mockData.getChartPoints(_selectedPeriod),
              ),
              statistics: _statistics,
            ),
          ),

          SizedBox(height: _sectionSpacing),

          FadeSlideAnimation(
            delay: const Duration(milliseconds: 500),
            child: MuscleDistributionCard(
              statistics: _muscleStatisticsCache.putIfAbsent(
                _selectedPeriod,
                () => _mockData.getMuscleStatistics(_selectedPeriod),
              ),
            ),
          ),

          SizedBox(height: _sectionSpacing),

          FadeSlideAnimation(
            delay: const Duration(milliseconds: 600),
            child: FrequentExercisesCard(
              exercises: _frequentExercisesCache.putIfAbsent(
                _selectedPeriod,
                () => _mockData.getFrequentExercises(_selectedPeriod),
              ),
            ),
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

    return ScaleTapAnimation(
      pressedScale: 0.96,
      child: Container(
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

    final List<Widget> cards = [
      StatisticsSummaryCard(
        icon: Icons.fitness_center,
        title: _strings.totalWorkouts,
        value: _formatNumber(statistics.workoutCount),
        numericValue: statistics.workoutCount,
        valueFormatter: _formatNumber,
      ),

      StatisticsSummaryCard(
        icon: Icons.timer_outlined,
        title: _strings.totalWorkoutDuration,
        value: _formatDuration(statistics.totalDuration),
        numericValue: statistics.totalDuration.inMinutes,
        valueFormatter: (value) {
          return _formatDuration(Duration(minutes: value.round()));
        },
      ),

      StatisticsSummaryCard(
        icon: Icons.monitor_weight_outlined,
        title: _strings.totalVolume,
        value: _strings.formatWeight(
          statistics.totalVolume.round(),
          groupThousands: true,
        ),
        numericValue: statistics.totalVolume,
        valueFormatter: (value) {
          return _strings.formatWeight(value.round(), groupThousands: true);
        },
      ),

      StatisticsSummaryCard(
        icon: Icons.layers_outlined,
        title: _strings.completedSets,
        value: _formatNumber(statistics.completedSetCount),
        numericValue: statistics.completedSetCount,
        valueFormatter: _formatNumber,
      ),

      StatisticsSummaryCard(
        icon: Icons.repeat,
        title: _strings.totalRepetitions,
        value: _formatNumber(statistics.totalRepetitions),
        numericValue: statistics.totalRepetitions,
        valueFormatter: _formatNumber,
      ),

      StatisticsSummaryCard(
        icon: Icons.access_time,
        title: _strings.averageWorkoutDuration,
        value: _formatDuration(statistics.averageWorkoutDuration),
        numericValue: statistics.averageWorkoutDuration.inMinutes,
        valueFormatter: (value) {
          return _formatDuration(Duration(minutes: value.round()));
        },
      ),
    ];

    return GridView.builder(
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
      itemCount: cards.length,
      itemBuilder: (context, index) {
        return FadeSlideAnimation(
          delay: AppAnimationDuration.staggerInterval * (index + 1),
          child: cards[index],
        );
      },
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

  String _formatNumber(num value) =>
      _strings.formatNumber(value.round(), groupThousands: true);
}
