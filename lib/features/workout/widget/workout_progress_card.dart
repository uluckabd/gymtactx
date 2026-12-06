import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/digit_transition.dart';
import 'package:gymtactx/product/formatting/duration_format.dart';
import 'package:gymtactx/product/widgets/selection_builder.dart';
import 'package:gymtactx/features/workout/controller/workout_controller.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';

import '../../../product/language/app_strings.dart';

import '../../../product/animation/app_animation_duration.dart';

class WorkoutProgressCard extends StatelessWidget {
  const WorkoutProgressCard({super.key, required this.controller});

  final WorkoutController controller;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _buildDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectionBuilder<String>(
            listenable: controller,
            select: () => controller.session.title,
            builder: (context, title) => _buildTitle(context),
          ),
          const SizedBox(height: 16),
          _buildStatistics(),
          const SizedBox(height: 16),
          SelectionBuilder<double>(
            listenable: controller,
            select: () =>
                controller.session.progress.clamp(0.0, 1.0).toDouble(),
            builder: (context, progress) => _buildProgress(context, progress),
          ),
        ],
      ),
    );
  }

  BoxDecoration _buildDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      color: colorScheme.onSurface.withValues(alpha: 0.055),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: colorScheme.outline.withValues(alpha: 0.25)),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      controller.session.title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: SelectionBuilder<String>(
            listenable: controller.time,
            select: () => _formattedDuration,
            builder: (context, duration) {
              return _ProgressStatistic(
                icon: Icons.timer_outlined,
                value: duration,
                title: _strings.duration,
                shouldAnimateDigits: true,
              );
            },
          ),
        ),
        Expanded(
          child: SelectionBuilder<String>(
            listenable: controller,
            select: () =>
                '${controller.session.completedSetCount}/'
                '${controller.session.totalSetCount}',
            builder: (context, sets) {
              return _ProgressStatistic(
                icon: Icons.layers_outlined,
                value: sets,
                title: _strings.set,
                shouldAnimateDigits: true,
              );
            },
          ),
        ),
        Expanded(
          child: SelectionBuilder<double>(
            listenable: controller,
            select: () => controller.session.totalVolume,
            builder: (context, volume) {
              return _ProgressStatistic(
                icon: Icons.monitor_weight_outlined,
                value: _strings.formatWeight(volume),
                title: _strings.workoutVolume,
                numericValue: volume,
                valueFormatter: (value) => _strings.formatWeight(value),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildProgress(BuildContext context, double progress) {
    final theme = Theme.of(context);
    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: areAnimationsDisabled ? progress : 0,
        end: progress,
      ),
      duration: areAnimationsDisabled
          ? Duration.zero
          : AppAnimationDuration.slow,
      curve: AppAnimationCurve.entrance,
      builder: (context, value, child) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 6,
                color: theme.colorScheme.primary,
                backgroundColor: theme.colorScheme.onSurface.withValues(
                  alpha: 0.10,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _strings.workoutProgressLabel((value * 100).round()),
              style: theme.textTheme.bodySmall,
            ),
          ],
        );
      },
    );
  }

  String get _formattedDuration => formatElapsedDuration(controller.time.value.elapsed);
}

class _ProgressStatistic extends StatelessWidget {
  const _ProgressStatistic({
    required this.icon,
    required this.value,
    required this.title,
    this.shouldAnimateDigits = false,
    this.numericValue,
    this.valueFormatter,
  });

  final IconData icon;
  final String value;
  final String title;

  final bool shouldAnimateDigits;
  final double? numericValue;
  final String Function(double)? valueFormatter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(icon, size: 24, color: theme.colorScheme.primary),
        const SizedBox(height: 8),
        FittedBox(fit: BoxFit.scaleDown, child: _buildAnimatedValue(context)),
        const SizedBox(height: 4),
        Text(
          title,
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildAnimatedValue(BuildContext context) {
    final theme = Theme.of(context);

    final style = theme.textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.bold,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    final number = numericValue;
    final formatter = valueFormatter;

    if (areAnimationsDisabled) {
      return Text(value, style: style);
    }

    if (number != null && formatter != null) {
      return TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: number),
        duration: AppAnimationDuration.slow,
        curve: AppAnimationCurve.entrance,
        builder: (context, animatedValue, child) {
          return Text(formatter(animatedValue), style: style);
        },
      );
    }

    if (shouldAnimateDigits) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(value.length, (index) {
          final character = value[index];
          if (character == ':' || character == '/') {
            return Text(character, style: style);
          }

          return AnimatedSwitcher(
            duration: AppAnimationDuration.counter,
            switchInCurve: AppAnimationCurve.entrance,
            switchOutCurve: AppAnimationCurve.exit,
            transitionBuilder: buildDigitTransition,
            child: Text(character, key: ValueKey(character), style: style),
          );
        }),
      );
    }

    return Text(value, style: style);
  }
}
