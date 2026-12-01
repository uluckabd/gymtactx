import 'package:flutter/material.dart';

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
    return Column(
      children: List.generate(exercises.length, (index) {
        return Column(
          children: [
            _FrequentExerciseItem(exercise: exercises[index], rank: index + 1),
            if (index < exercises.length - 1) const Divider(height: 24),
          ],
        );
      }),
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

    return Text(
      rank.toString().padLeft(2, '0'),
      style: theme.textTheme.titleLarge?.copyWith(
        color: theme.colorScheme.primary,
        fontWeight: FontWeight.bold,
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

    return Text(
      '${exercise.workoutCount} ${_strings.times}',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.primary,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
