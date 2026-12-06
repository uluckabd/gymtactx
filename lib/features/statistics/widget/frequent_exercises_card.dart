import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';

import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import '../model/frequent_exercise.dart';

class FrequentExercisesCard extends StatelessWidget {
  const FrequentExercisesCard({super.key, required this.exercises});

  final List<FrequentExercise> exercises;

  final _strings = const AppStrings();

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
          if (exercises.isEmpty)
            _buildEmptyState(context)
          else
            _buildExerciseList(),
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
            _strings.frequentExercises,
            style: theme.textTheme.titleMedium,
          ),
        ),
        Icon(Icons.leaderboard_outlined, color: theme.colorScheme.primary),
      ],
    );
  }

  Widget _buildExerciseList() {
    final exerciseIndices = <String, int>{
      for (int index = 0; index < exercises.length; index++)
        exercises[index].exercise.name: index,
    };

    return ListView.separated(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: exercises.length,
      findChildIndexCallback: (key) {
        if (key is ValueKey<String>) {
          final index = exerciseIndices[key.value];

          return index == null ? null : index * 2;
        }

        return null;
      },
      separatorBuilder: (context, index) {
        return const Divider(height: 24);
      },
      itemBuilder: (context, index) {
        final exercise = exercises[index];
        final int delayIndex = index > 3 ? 3 : index;

        return FadeSlideAnimation(
          key: ValueKey(exercise.exercise.name),
          delay: AppAnimationDuration.staggerInterval * delayIndex,
          child: _FrequentExerciseItem(exercise: exercise, rank: index + 1),
        );
      },
    );
  }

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
}

class _FrequentExerciseItem extends StatelessWidget {
  const _FrequentExerciseItem({required this.exercise, required this.rank});

  final FrequentExercise exercise;
  final int rank;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _buildRank(context),
        const SizedBox(width: 12),
        _buildIcon(context),
        const SizedBox(width: 12),
        Expanded(child: _buildExerciseInformation(context)),
        const SizedBox(width: 8),
        _buildWorkoutCount(context),
      ],
    );
  }

  Widget _buildRank(BuildContext context) {
    final theme = Theme.of(context);

    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.counter,
      switchInCurve: AppAnimationCurve.entrance,
      switchOutCurve: AppAnimationCurve.exit,
      child: Text(
        rank.toString().padLeft(2, '0'),
        key: ValueKey(rank),
        style: theme.textTheme.titleLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildIcon(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(Icons.fitness_center, color: colorScheme.primary, size: 22),
    );
  }

  Widget _buildExerciseInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          exercise.exercise.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          exercise.exercise.muscleGroup?.title ?? '',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildWorkoutCount(BuildContext context) {
    final theme = Theme.of(context);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    final style = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.primary,
      fontWeight: FontWeight.w600,
    );

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: areAnimationsDisabled ? exercise.workoutCount.toDouble() : 0,
        end: exercise.workoutCount.toDouble(),
      ),
      duration: areAnimationsDisabled
          ? Duration.zero
          : AppAnimationDuration.progress,
      curve: AppAnimationCurve.entrance,
      builder: (context, value, child) {
        return Text(
          '${value.round()} ${_strings.times}',
          style: style,
        );
      },
    );
  }
}
