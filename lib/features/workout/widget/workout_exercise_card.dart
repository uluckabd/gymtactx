import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../model/workout_exercise.dart';
import '../../program/model/exercise.dart';

class WorkoutExerciseCard extends StatelessWidget {
  const WorkoutExerciseCard({
    super.key,
    required this.workoutExercise,
    required this.onTap,
  });

  final WorkoutExercise workoutExercise;
  final VoidCallback onTap;

  final _strings = const AppStrings();

  final double _radius = 12;
  final double _padding = 12;
  final double _iconSize = 42;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.055),
      shape: _buildShape(context),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(_padding),
          child: Row(
            children: [
              _buildExerciseIcon(context),
              const SizedBox(width: 12),
              Expanded(child: _buildExerciseInformation(context)),
              const SizedBox(width: 8),
              _buildRecommendation(context),
            ],
          ),
        ),
      ),
    );
  }

  RoundedRectangleBorder _buildShape(BuildContext context) {
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
      side: BorderSide(
        color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.25),
      ),
    );
  }

  Widget _buildExerciseIcon(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: _iconSize,
      height: _iconSize,
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(Icons.fitness_center, color: colorScheme.primary, size: 24),
    );
  }

  Widget _buildExerciseInformation(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          workoutExercise.exercise.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(_exerciseSubtitle, style: textTheme.bodySmall),
      ],
    );
  }

  Widget _buildRecommendation(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          _recommendationText,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (workoutExercise.recommendedWeight > 0) ...[
          const SizedBox(height: 4),
          Text(
            '${_formatNumber(workoutExercise.recommendedWeight)} '
            '${_strings.kilogram}',
            style: theme.textTheme.bodySmall,
          ),
        ],
      ],
    );
  }

  String get _exerciseSubtitle {
    return workoutExercise.exercise.muscleGroup?.title ??
        workoutExercise.exercise.category.title;
  }

  String get _recommendationText {
    final int sets = workoutExercise.recommendedSetCount;
    final int reps = workoutExercise.recommendedRepetitions;
    final int seconds = workoutExercise.recommendedDurationSeconds;
    final double distance = workoutExercise.recommendedDistanceKm;

    if (seconds > 0) {
      if (seconds % 60 == 0) {
        return '$sets × ${seconds ~/ 60} ${_strings.minute}';
      }

      return '$sets × $seconds ${_strings.second}';
    }

    if (distance > 0) {
      return '$sets × ${_formatNumber(distance)} km';
    }

    if (reps > 0) {
      return '$sets × $reps';
    }

    return '$sets ${_strings.set}';
  }

  String _formatNumber(double value) {
    if (value == value.truncateToDouble()) {
      return value.toStringAsFixed(0);
    }

    return value.toString();
  }
}
