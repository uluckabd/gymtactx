import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';

import '../../program/model/exercise.dart';
import '../model/exercise_detail.dart';

class ExerciseLibraryCard extends StatelessWidget {
  const ExerciseLibraryCard({
    super.key,
    required this.detail,
    required this.onTap,
  });

  final ExerciseDetail detail;
  final VoidCallback onTap;

  final double _imageSize = 64;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderRadius = BorderRadius.circular(14);

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: borderRadius,
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Row(
            children: [
              _buildExerciseImage(context),
              const SizedBox(width: 12),
              Expanded(child: _buildExerciseInformation(context)),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExerciseImage(BuildContext context) {
    final String? imagePath = detail.imagePath;

    if (imagePath == null || imagePath.isEmpty) {
      return _buildPlaceholderImage(context);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.asset(
        imagePath,
        width: _imageSize,
        height: _imageSize,
        fit: BoxFit.cover,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded ||
              MediaQuery.disableAnimationsOf(context)) {
            return child;
          }

          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: AppAnimationDuration.cardEntrance,
            curve: AppAnimationCurve.entrance,
            child: child,
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholderImage(context);
        },
      ),
    );
  }

  Widget _buildPlaceholderImage(BuildContext context) {
    final theme = Theme.of(context);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Container(
      width: _imageSize,
      height: _imageSize,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: areAnimationsDisabled ? 1.0 : 0.75, end: 1.0),
        duration: areAnimationsDisabled
            ? Duration.zero
            : AppAnimationDuration.slow,
        curve: AppAnimationCurve.softBounce,
        builder: (context, scale, child) {
          return Transform.scale(scale: scale, child: child);
        },
        child: Icon(
          Icons.fitness_center_rounded,
          size: 30,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildExerciseInformation(BuildContext context) {
    final theme = Theme.of(context);

    final String muscleName = detail.exercise.muscleGroup?.title ?? '';

    final String equipmentName = detail.equipment.title;

    final String subtitle = [
      if (muscleName.isNotEmpty) muscleName,
      equipmentName,
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          detail.exercise.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          detail.difficulty.title,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
