import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';

import '../../../product/language/app_strings.dart';
import '../model/exercise_performance.dart';

class ExercisePerformanceSummary extends StatefulWidget {
  const ExercisePerformanceSummary({super.key, required this.performances});

  final List<ExercisePerformance> performances;

  @override
  State<ExercisePerformanceSummary> createState() =>
      _ExercisePerformanceSummaryState();
}

class _ExercisePerformanceSummaryState
    extends State<ExercisePerformanceSummary> {
  final _strings = const AppStrings();

  final double _padding = 16;
  final double _spacing = 16;

  List<ExercisePerformance> get performances => widget.performances;

  late ExercisePerformance _bestSet;
  double _highestSetVolume = 0;
  double _highestWorkoutVolume = 0;

  late DateTime _firstRecordDate;
  late DateTime _lastRecordDate;

  @override
  void initState() {
    super.initState();
    _calculateSummary();
  }

  @override
  void didUpdateWidget(covariant ExercisePerformanceSummary oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!identical(oldWidget.performances, performances)) {
      _calculateSummary();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(_padding),
      decoration: _buildDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context),
          SizedBox(height: _spacing),
          if (performances.isEmpty)
            _buildEmptyState(context)
          else
            _buildSummary(context),
        ],
      ),
    );
  }

  BoxDecoration _buildDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: colorScheme.outline),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.performanceSummary,
            style: theme.textTheme.titleMedium,
          ),
        ),
        Icon(Icons.analytics_outlined, color: theme.colorScheme.primary),
      ],
    );
  }

  // Performans özeti

  Widget _buildSummary(BuildContext context) {
    final bestSet = _bestSet;

    final List<Widget> items = [
      _SummaryItem(
        icon: Icons.fitness_center,
        title: _strings.bestSet,
        value:
            '${_formatWeight(bestSet.bestSetWeight)}'
            ' × ${bestSet.bestSetRepetitions}',
      ),
      _SummaryItem(
        icon: Icons.layers_outlined,
        title: _strings.highestSetVolume,
        value: _formatWeight(_highestSetVolume),
        numericValue: _highestSetVolume,
        valueFormatter: _formatWeight,
      ),
      _SummaryItem(
        icon: Icons.bar_chart,
        title: _strings.highestWorkoutVolume,
        value: _formatWeight(_highestWorkoutVolume),
        numericValue: _highestWorkoutVolume,
        valueFormatter: _formatWeight,
      ),
      _SummaryItem(
        icon: Icons.calendar_today_outlined,
        title: _strings.firstRecord,
        value: _formatDate(_firstRecordDate),
      ),
      _SummaryItem(
        icon: Icons.event_available_outlined,
        title: _strings.lastRecord,
        value: _formatDate(_lastRecordDate),
      ),
    ];

    return ListView.separated(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (context, index) {
        return const Divider(height: 26);
      },
      itemBuilder: (context, index) {
        return FadeSlideAnimation(
          delay: AppAnimationDuration.staggerInterval * index,
          child: items[index],
        );
      },
    );
  }

  void _calculateSummary() {
    _highestSetVolume = 0;
    _highestWorkoutVolume = 0;

    if (performances.isEmpty) return;

    _bestSet = performances.first;
    _firstRecordDate = performances.first.date;
    _lastRecordDate = performances.first.date;

    for (final performance in performances) {
      if (performance.bestSetWeight > _bestSet.bestSetWeight ||
          (performance.bestSetWeight == _bestSet.bestSetWeight &&
              performance.bestSetRepetitions > _bestSet.bestSetRepetitions)) {
        _bestSet = performance;
      }

      final setVolume =
          performance.bestSetWeight * performance.bestSetRepetitions;

      if (setVolume > _highestSetVolume) {
        _highestSetVolume = setVolume;
      }

      if (performance.totalVolume > _highestWorkoutVolume) {
        _highestWorkoutVolume = performance.totalVolume;
      }

      if (performance.date.isBefore(_firstRecordDate)) {
        _firstRecordDate = performance.date;
      }

      if (performance.date.isAfter(_lastRecordDate)) {
        _lastRecordDate = performance.date;
      }
    }
  }
  // Boş veri durumu

  Widget _buildEmptyState(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Text(
        _strings.noStatistics,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }

  // Formatlama işlemleri

  String _formatWeight(double weight) {
    final parts = weight
        .toStringAsFixed(weight == weight.roundToDouble() ? 0 : 1)
        .split('.');

    final integerPart = parts.first.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    final value = parts.length > 1 ? '$integerPart,${parts.last}' : integerPart;

    return '$value ${_strings.kilogram}';
  }

  String _formatDate(DateTime date) {
    final month = _strings.monthNames[date.month - 1];

    return '${date.day} $month ${date.year}';
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.icon,
    required this.title,
    required this.value,
    this.numericValue,
    this.valueFormatter,
  });

  final IconData icon;
  final String title;
  final String value;

  final double? numericValue;
  final String Function(double)? valueFormatter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(title, style: theme.textTheme.bodySmall)),
        const SizedBox(width: 8),
        Flexible(child: _buildAnimatedValue(context)),
      ],
    );
  }

  Widget _buildAnimatedValue(BuildContext context) {
    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    final number = numericValue;
    final formatter = valueFormatter;

    if (animationsDisabled) {
      return _buildValueText(context, value);
    }

    if (number != null && formatter != null) {
      return TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: number),
        duration: AppAnimationDuration.progress,
        curve: AppAnimationCurve.entrance,
        builder: (context, animatedValue, child) {
          return _buildValueText(context, formatter(animatedValue));
        },
      );
    }

    return AnimatedSwitcher(
      duration: AppAnimationDuration.normal,
      switchInCurve: AppAnimationCurve.entrance,
      switchOutCurve: AppAnimationCurve.exit,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.centerRight,
          children: [
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        );
      },
      child: KeyedSubtree(
        key: ValueKey(value),
        child: _buildValueText(context, value),
      ),
    );
  }

  Widget _buildValueText(BuildContext context, String text) {
    final theme = Theme.of(context);

    return Text(
      text,
      textAlign: TextAlign.end,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurface,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
