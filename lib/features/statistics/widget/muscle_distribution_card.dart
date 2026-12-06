import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import '../model/muscle_statistics.dart';

class MuscleDistributionCard extends StatefulWidget {
  const MuscleDistributionCard({super.key, required this.statistics});

  final List<MuscleStatistics> statistics;

  @override
  State<MuscleDistributionCard> createState() => _MuscleDistributionCardState();
}

class _MuscleDistributionCardState extends State<MuscleDistributionCard> {
  final _strings = const AppStrings();

  final double _padding = 16;
  final double _spacing = 16;
  final double _chartSize = 146;

  final ValueNotifier<bool> _shouldShowAllMuscleGroups = ValueNotifier<bool>(
    false,
  );

  MuscleGroup? _selectedMuscleGroup;

  late int _totalSets;
  late int _maximumSets;
  late List<MuscleStatistics> _sortedStatistics;
  late List<MuscleStatistics> _chartStatistics;
  late List<MuscleStatistics> _topStatistics;
  late Map<MuscleGroup, MuscleStatistics> _statisticsByGroup;

  @override
  void initState() {
    super.initState();
    _prepareStatistics();
  }

  void _prepareStatistics() {
    _sortedStatistics = [...widget.statistics]
      ..sort(
        (first, second) =>
            second.completedSetCount.compareTo(first.completedSetCount),
      );

    _totalSets = 0;
    _chartStatistics = [];
    _statisticsByGroup = {};

    for (final item in _sortedStatistics) {
      _totalSets += item.completedSetCount;
      if (item.completedSetCount > 0) {
        _chartStatistics.add(item);
        _statisticsByGroup.putIfAbsent(item.muscleGroup, () => item);
      }
    }

    _maximumSets = _sortedStatistics.isEmpty
        ? 0
        : _sortedStatistics.first.completedSetCount;
    _topStatistics = _sortedStatistics.take(3).toList();
  }

  @override
  void didUpdateWidget(covariant MuscleDistributionCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!identical(oldWidget.statistics, widget.statistics)) {
      _prepareStatistics();
      if (!_statisticsByGroup.containsKey(_selectedMuscleGroup)) {
        _selectedMuscleGroup = null;
      }
    }
  }

  @override
  void dispose() {
    _shouldShowAllMuscleGroups.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(_padding),
      decoration: _buildDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          SizedBox(height: _spacing),
          if (_totalSets <= 0)
            _buildEmptyState()
          else ...[
            _buildChartSection(),
            SizedBox(height: _spacing),
            const Divider(),
            SizedBox(height: _spacing),
            ValueListenableBuilder<bool>(
              valueListenable: _shouldShowAllMuscleGroups,
              builder: (context, shouldShowAllMuscleGroups, child) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildMuscleDetails(shouldShowAllMuscleGroups),
                    _buildShowAllButton(shouldShowAllMuscleGroups),
                  ],
                );
              },
            ),
          ],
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

  // Başlık

  Widget _buildHeader() {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.muscleDistribution,
            style: theme.textTheme.titleMedium,
          ),
        ),
        Icon(Icons.donut_large, color: theme.colorScheme.primary),
      ],
    );
  }

  // Halka grafik

  Widget _buildChartSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 280) {
          return Column(
            children: [
              _buildChartContainer(),
              SizedBox(height: _spacing),
              _buildLegend(),
            ],
          );
        }

        return Row(
          children: [
            _buildChartContainer(),
            SizedBox(width: _spacing),
            Expanded(child: _buildLegend()),
          ],
        );
      },
    );
  }

  Widget _buildChartContainer() {
    return SizedBox(
      width: _chartSize,
      height: _chartSize,
      child: _buildPieChart(),
    );
  }

  Widget _buildPieChart() {
    return Stack(
      alignment: Alignment.center,
      children: [
        PieChart(
          PieChartData(
            sections: _buildChartSections(),
            centerSpaceRadius: 43,
            sectionsSpace: 3,
            startDegreeOffset: -90,
            pieTouchData: _buildTouchData(),
          ),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.slow,
          curve: AppAnimationCurve.entrance,
        ),
        IgnorePointer(child: _buildChartCenter()),
      ],
    );
  }

  List<PieChartSectionData> _buildChartSections() {
    return _chartStatistics.map((item) {
      final isSelected = _selectedMuscleGroup == item.muscleGroup;

      return PieChartSectionData(
        value: item.completedSetCount.toDouble(),
        color: _getMuscleColor(item.muscleGroup),
        radius: isSelected ? 27 : 20,
        showTitle: false,
      );
    }).toList();
  }

  Widget _buildChartCenter() {
    final theme = Theme.of(context);
    final selected = _selectedStatistics;

    final int total = selected?.completedSetCount ?? _totalSets;

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return SizedBox(
      width: 80,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: areAnimationsDisabled ? total.toDouble() : 0,
              end: total.toDouble(),
            ),
            duration: areAnimationsDisabled
                ? Duration.zero
                : AppAnimationDuration.progress,
            curve: AppAnimationCurve.entrance,
            builder: (context, value, child) {
              return FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${value.round()}',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              );
            },
          ),
          AnimatedSwitcher(
            duration: areAnimationsDisabled
                ? Duration.zero
                : AppAnimationDuration.normal,
            child: Text(
              selected?.muscleGroup.title ?? _strings.totalSets,
              key: ValueKey(_selectedMuscleGroup),
              textAlign: TextAlign.center,
              maxLines: 2,
              style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
            ),
          ),
        ],
      ),
    );
  }

  MuscleStatistics? get _selectedStatistics =>
      _statisticsByGroup[_selectedMuscleGroup];

  // Grafik etkileşimi

  PieTouchData _buildTouchData() {
    return PieTouchData(
      touchCallback: (event, response) {
        if (event is! FlTapUpEvent) {
          return;
        }

        final index = response?.touchedSection?.touchedSectionIndex;

        final statistics = _chartStatistics;

        if (index == null || index < 0 || index >= statistics.length) {
          return;
        }

        _handleMuscleSelection(statistics[index].muscleGroup);
      },
    );
  }

  void _handleMuscleSelection(MuscleGroup muscleGroup) {
    setState(() {
      _selectedMuscleGroup = _selectedMuscleGroup == muscleGroup
          ? null
          : muscleGroup;
    });
  }

  // Grafik açıklamaları

  Widget _buildLegend() {
    return Column(
      children: _chartStatistics.map((item) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: _buildLegendItem(item),
        );
      }).toList(),
    );
  }

  Widget _buildLegendItem(MuscleStatistics item) {
    final theme = Theme.of(context);

    final isSelected = _selectedMuscleGroup == item.muscleGroup;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _handleMuscleSelection(item.muscleGroup),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: _getMuscleColor(item.muscleGroup),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              item.muscleGroup.title,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface,
              ),
            ),
          ),
          Text(
            _strings.formatPercentage(item.getPercentage(_totalSets).round()),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  // Kas grubu detayları

  Widget _buildMuscleDetails(bool shouldShowAllMuscleGroups) {
    final statistics = shouldShowAllMuscleGroups
        ? _sortedStatistics
        : _topStatistics;

    return AnimatedSize(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.slow,
      curve: AppAnimationCurve.smooth,
      alignment: Alignment.topCenter,
      child: Column(
        children: statistics.map((item) {
          return Padding(
            key: ValueKey(item.muscleGroup),
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildMuscleDetail(item),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildMuscleDetail(MuscleStatistics item) {
    final theme = Theme.of(context);

    final int maximumSets = _maximumSets;

    final double progress = maximumSets > 0
        ? (item.completedSetCount / maximumSets).clamp(0.0, 1.0).toDouble()
        : 0.0;

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    final Duration duration = areAnimationsDisabled
        ? Duration.zero
        : AppAnimationDuration.chart;

    final muscleColor = _getMuscleColor(item.muscleGroup);

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                item.muscleGroup.title,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(
                begin: areAnimationsDisabled
                    ? item.completedSetCount.toDouble()
                    : 0,
                end: item.completedSetCount.toDouble(),
              ),
              duration: duration,
              curve: AppAnimationCurve.entrance,
              builder: (context, value, child) {
                return Text(
                  '${value.round()} ${_strings.set}',
                  style: theme.textTheme.bodySmall,
                );
              },
            ),
          ],
        ),

        const SizedBox(height: 8),

        TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: areAnimationsDisabled ? progress : 0,
            end: progress,
          ),
          duration: duration,
          curve: AppAnimationCurve.entrance,
          builder: (context, value, child) {
            return ClipRRect(
              borderRadius: const BorderRadius.all(Radius.circular(8)),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 6,
                color: muscleColor,
                backgroundColor: theme.colorScheme.outline,
              ),
            );
          },
        ),
      ],
    );
  }

  // Tüm kas gruplarını göster

  Widget _buildShowAllButton(bool shouldShowAllMuscleGroups) {
    if (widget.statistics.length <= 3) {
      return const SizedBox.shrink();
    }

    return ScaleTapAnimation(
      child: TextButton(
        onPressed: () {
          _shouldShowAllMuscleGroups.value = !shouldShowAllMuscleGroups;
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                shouldShowAllMuscleGroups
                    ? _strings.showLess
                    : _strings.showAllMuscleGroups,
              ),
            ),
            const SizedBox(width: 4),
            AnimatedRotation(
              turns: shouldShowAllMuscleGroups ? 0.5 : 0,
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppAnimationDuration.normal,
              curve: AppAnimationCurve.smooth,
              child: const Icon(Icons.keyboard_arrow_down, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(_strings.noMuscleStatistics, textAlign: TextAlign.center),
    );
  }

  // Kas grubu renkleri

  Color _getMuscleColor(MuscleGroup muscleGroup) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;

    switch (muscleGroup) {
      case MuscleGroup.back:
        return primaryColor;

      case MuscleGroup.chest:
        return const Color(0xFF38BDF8);

      case MuscleGroup.leg:
        return const Color(0xFFA855F7);

      case MuscleGroup.biceps:
        return const Color(0xFFFF872E);

      case MuscleGroup.triceps:
        return const Color(0xFFF43F5E);

      case MuscleGroup.shoulder:
        return const Color(0xFF14B8A6);

      case MuscleGroup.forearm:
        return const Color(0xFF94A3B8);
    }
  }
}
