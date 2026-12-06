import 'package:gymtactx/features/statistics/widget/exercise_performance_chart_optimized.dart';

import '../../../product/animation/app_animation_curve.dart';
import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import '../data/statistics_mock_data.dart';
import '../model/exercise_performance.dart';
import 'exercise_performance_summary.dart';
import 'statistics_summary_card.dart';

class ExercisePerformanceView extends StatefulWidget {
  const ExercisePerformanceView({
    super.key,
    this.selectedExercise,
    this.onExerciseChanged,
  });

  final Exercise? selectedExercise;
  final ValueChanged<Exercise>? onExerciseChanged;

  @override
  State<ExercisePerformanceView> createState() =>
      _ExercisePerformanceViewState();
}

class _ExercisePerformanceViewState extends State<ExercisePerformanceView>
    with AutomaticKeepAliveClientMixin {
  final _strings = const AppStrings();
  final _mockData = const StatisticsMockData();

  final double _padding = 16;
  final double _sectionSpacing = 24;
  final double _itemSpacing = 12;

  late final List<Exercise> _exercises;
  late Exercise _selectedExercise;

  static const int _maxCachedExercises = 10;
  final Map<String, _ExercisePerformanceData> _performanceCache = {};

  _ExercisePerformanceData get _performanceData {
    final key = _selectedExercise.name;

    final cachedData = _performanceCache.remove(key);

    if (cachedData != null) {
      _performanceCache[key] = cachedData;
      return cachedData;
    }

    final data = _ExercisePerformanceData(
      _mockData.getExercisePerformance(_selectedExercise),
    );

    if (_performanceCache.length >= _maxCachedExercises) {
      _performanceCache.remove(_performanceCache.keys.first);
    }

    _performanceCache[key] = data;

    return data;
  }

  List<ExercisePerformance> get _performances => _performanceData.performances;

  @override
  void initState() {
    super.initState();

    _exercises = _mockData.exercises;

    _selectedExercise =
        _findExercise(widget.selectedExercise) ?? _exercises.first;
  }

  @override
  void didUpdateWidget(covariant ExercisePerformanceView oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedExercise == widget.selectedExercise) return;

    final exercise = _findExercise(widget.selectedExercise);

    if (exercise != null) {
      _selectedExercise = exercise;
    }
  }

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

          SizedBox(height: _sectionSpacing),

          FadeSlideAnimation(
            delay: const Duration(milliseconds: 100),
            child: _buildExerciseSelector(),
          ),

          SizedBox(height: _sectionSpacing),

          FadeSlideAnimation(
            delay: const Duration(milliseconds: 200),
            child: _buildPerformanceCard(),
          ),

          SizedBox(height: _sectionSpacing),

          FadeSlideAnimation(
            delay: const Duration(milliseconds: 300),
            child: ExercisePerformanceChart(performances: _performances),
          ),

          SizedBox(height: _sectionSpacing),

          FadeSlideAnimation(
            delay: const Duration(milliseconds: 400),
            child: ExercisePerformanceSummary(performances: _performances),
          ),
        ],
      ),
    );
  }

  // Sayfa başlığı

  Widget _buildHeader() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_strings.exerciseAnalysis, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 6),
        Text(
          _strings.exerciseAnalysisDescription,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  // Hareket seçimi

  Widget _buildExerciseSelector() {
    final theme = Theme.of(context);

    return ScaleTapAnimation(
      pressedScale: 0.97,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: _buildDecoration(),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<Exercise>(
            value: _selectedExercise,
            isExpanded: true,
            dropdownColor: theme.colorScheme.surface,
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: theme.colorScheme.primary,
            ),
            items: _exercises.map((exercise) {
              return DropdownMenuItem<Exercise>(
                value: exercise,
                child: Text(exercise.name),
              );
            }).toList(),
            onChanged: _handleExerciseChanged,
          ),
        ),
      ),
    );
  }

  Exercise? _findExercise(Exercise? exercise) {
    if (exercise == null) {
      return null;
    }

    for (final item in _exercises) {
      if (item.name == exercise.name) {
        return item;
      }
    }

    return null;
  }

  void _handleExerciseChanged(Exercise? exercise) {
    if (exercise == null || exercise == _selectedExercise) {
      return;
    }

    setState(() {
      _selectedExercise = exercise;
    });

    widget.onExerciseChanged?.call(exercise);
  }

  // Performans kartı

  Widget _buildPerformanceCard() {
    return Container(
      padding: EdgeInsets.all(_padding),
      decoration: _buildDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildExerciseInformation(),
          SizedBox(height: _sectionSpacing),
          if (_performances.isEmpty)
            _buildEmptyState()
          else
            _buildPerformanceMetrics(),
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

  Widget _buildExerciseInformation() {
    final theme = Theme.of(context);

    final Duration duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppAnimationDuration.normal;

    final bool isPositive = _strengthChange >= 0;

    return Row(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.fitness_center,
            color: theme.colorScheme.primary,
            size: 26,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: AnimatedSwitcher(
            duration: duration,
            switchInCurve: AppAnimationCurve.entrance,
            switchOutCurve: AppAnimationCurve.exit,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  ...previousChildren,
                  if (currentChild != null) currentChild,
                ],
              );
            },
            child: Column(
              key: ValueKey(_selectedExercise.name),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedExercise.name,
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  _selectedExercise.muscleGroup?.title ?? '',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),

        AnimatedSwitcher(
          duration: duration,
          child: Icon(
            isPositive ? Icons.trending_up : Icons.trending_down,
            key: ValueKey(isPositive),
            color: isPositive
                ? theme.colorScheme.primary
                : theme.colorScheme.error,
            size: 28,
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceMetrics() {
    final double? estimatedOneRepMax = _estimatedOneRepMax;

    final List<Widget> cards = [
      StatisticsSummaryCard(
        icon: Icons.history,
        title: _strings.firstWeight,
        value: _formatWeight(_firstWeight),
        numericValue: _firstWeight,
        valueFormatter: _formatWeight,
      ),

      StatisticsSummaryCard(
        icon: Icons.monitor_weight_outlined,
        title: _strings.maximumWeight,
        value: _formatWeight(_maximumWeight),
        numericValue: _maximumWeight,
        valueFormatter: _formatWeight,
      ),

      StatisticsSummaryCard(
        icon: Icons.trending_up,
        title: _strings.strengthChange,
        value: _formatPercentage(_strengthChange),
        numericValue: _strengthChange,
        valueFormatter: _formatPercentage,
      ),

      StatisticsSummaryCard(
        icon: Icons.bolt,
        title: _strings.estimatedOneRepMax,
        value: estimatedOneRepMax == null
            ? '-'
            : _formatWeight(estimatedOneRepMax),
        numericValue: estimatedOneRepMax,
        valueFormatter: _formatWeight,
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
          delay: AppAnimationDuration.staggerInterval * index,
          child: cards[index],
        );
      },
    );
  }
  // Performans hesaplamaları

  double get _firstWeight => _performanceData.firstWeight;

  double get _maximumWeight => _performanceData.maximumWeight;

  double get _strengthChange => _performanceData.strengthChange;

  double? get _estimatedOneRepMax => _performanceData.estimatedOneRepMax;

  // Boş veri durumu

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(_strings.noStatistics, textAlign: TextAlign.center),
    );
  }

  // Formatlama işlemleri

  String _formatWeight(double weight) {
    final value = weight == weight.roundToDouble()
        ? weight.toStringAsFixed(0)
        : weight.toStringAsFixed(1);

    return '${value.replaceAll('.', ',')} '
        '${_strings.kilogram}';
  }

  String _formatPercentage(double percentage) {
    final sign = percentage > 0 ? '+' : '';

    return '$sign${percentage.toStringAsFixed(1).replaceAll('.', ',')}%';
  }
}

class _ExercisePerformanceData {
  _ExercisePerformanceData(List<ExercisePerformance> source)
    : performances = List<ExercisePerformance>.unmodifiable(source) {
    firstWeight = performances.isEmpty ? 0.0 : performances.first.maximumWeight;
    strengthChange = firstWeight > 0
        ? ((performances.last.maximumWeight - firstWeight) / firstWeight) * 100
        : 0.0;

    double maximum = 0;
    double? estimatedMaximum;
    for (final performance in performances) {
      if (performance.maximumWeight > maximum) {
        maximum = performance.maximumWeight;
      }
      final estimated = performance.estimatedOneRepMax;
      if (estimated != null &&
          (estimatedMaximum == null || estimated > estimatedMaximum)) {
        estimatedMaximum = estimated;
      }
    }
    maximumWeight = maximum;
    estimatedOneRepMax = estimatedMaximum;
  }

  final List<ExercisePerformance> performances;
  late final double firstWeight;
  late final double maximumWeight;
  late final double strengthChange;
  late final double? estimatedOneRepMax;
}
