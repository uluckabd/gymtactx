import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../model/workout_session.dart';

class WorkoutOverviewCard extends StatelessWidget {
  const WorkoutOverviewCard({
    super.key,
    required this.session,
    required this.onStartPressed,
  });

  final WorkoutSession session;
  final VoidCallback onStartPressed;

  final _strings = const AppStrings();

  final double _radius = 16;
  final double _padding = 16;
  final double _spacing = 16;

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
          _buildProgramInformation(context),
          SizedBox(height: _spacing),
          const Divider(),
          SizedBox(height: _spacing),
          _buildStatistics(),
          SizedBox(height: _spacing),
          _buildStartButton(),
        ],
      ),
    );
  }

  BoxDecoration _buildDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      borderRadius: BorderRadius.circular(_radius),
      border: Border.all(color: colorScheme.primary.withValues(alpha: 0.25)),
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          colorScheme.primary.withValues(alpha: 0.10),
          colorScheme.onSurface.withValues(alpha: 0.04),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            _strings.todayWorkout,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Icon(Icons.calendar_month_outlined, color: colorScheme.primary),
      ],
    );
  }

  Widget _buildProgramInformation(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildProgramText(context)),
        const SizedBox(width: 12),
        _buildWorkoutVisual(context),
      ],
    );
  }

  Widget _buildProgramText(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          session.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        if (session.programName != null)
          Text(session.programName!, style: theme.textTheme.bodyMedium),
        if (!session.isFreeWorkout) ...[
          const SizedBox(height: 6),
          Text(
            _strings.trainerPlanned,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildWorkoutVisual(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colorScheme.primary.withValues(alpha: 0.07),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: animationsDisabled ? 1.0 : 0.0, end: 1.0),
        duration: animationsDisabled
            ? Duration.zero
            : AppAnimationDuration.achievement,
        curve: AppAnimationCurve.entrance,
        builder: (context, value, child) {
          return Transform.rotate(
            angle: -0.45 * value,
            child: Transform.scale(scale: 0.65 + (0.35 * value), child: child),
          );
        },
        child: Icon(Icons.fitness_center, size: 64, color: colorScheme.primary),
      ),
    );
  }

  Widget _buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: FadeSlideAnimation(
            child: _WorkoutStatistic(
              icon: Icons.fitness_center,
              value: session.exerciseCount,
              title: _strings.movementCount,
            ),
          ),
        ),
        Expanded(
          child: FadeSlideAnimation(
            delay: AppAnimationDuration.staggerInterval,
            child: _WorkoutStatistic(
              icon: Icons.layers_outlined,
              value: session.totalSetCount,
              title: _strings.set,
            ),
          ),
        ),
        Expanded(
          child: FadeSlideAnimation(
            delay: AppAnimationDuration.staggerInterval * 2,
            child: _WorkoutStatistic(
              icon: Icons.access_time,
              value: session.estimatedMinutes,
              suffix: ' ${_strings.minute}',
              title: _strings.estimatedDuration,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStartButton() {
    return ScaleTapAnimation(
      pressedScale: 0.96,
      child: SizedBox(
        height: 48,
        child: ElevatedButton.icon(
          onPressed: onStartPressed,
          icon: const Icon(Icons.play_circle_outline),
          label: Text(
            session.isOngoing ? _strings.resumeWorkout : _strings.startWorkout,
          ),
        ),
      ),
    );
  }
}

class _WorkoutStatistic extends StatelessWidget {
  const _WorkoutStatistic({
    required this.icon,
    required this.value,
    required this.title,
    this.suffix = '',
  });

  final IconData icon;
  final int? value;
  final String title;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 24),
        const SizedBox(height: 8),
        _buildAnimatedValue(context),
        const SizedBox(height: 4),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildAnimatedValue(BuildContext context) {
    final theme = Theme.of(context);
    final number = value;

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    if (number == null) {
      return Text(
        '-',
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      );
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: animationsDisabled ? number.toDouble() : 0,
        end: number.toDouble(),
      ),
      duration: animationsDisabled
          ? Duration.zero
          : AppAnimationDuration.progress,
      curve: AppAnimationCurve.entrance,
      builder: (context, animatedValue, child) {
        return FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${animatedValue.round()}$suffix',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        );
      },
    );
  }
}
