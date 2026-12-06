import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';

import '../../../product/language/app_strings.dart';
import '../model/exercise_detail.dart';
import '../model/workout_template.dart';

class WorkoutTemplateCard extends StatelessWidget {
  const WorkoutTemplateCard({
    super.key,
    required this.program,
    required this.onTap,
  });

  final WorkoutTemplate program;
  final VoidCallback onTap;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderRadius = BorderRadius.circular(16);

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: borderRadius,
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProgramImage(context),
              Expanded(child: _buildProgramInformation(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgramImage(BuildContext context) {
    final String? imagePath = program.imagePath;

    if (imagePath == null || imagePath.isEmpty) {
      return _buildPlaceholder(context);
    }

    return Image.asset(
      imagePath,
      width: double.infinity,
      height: 110,
      fit: BoxFit.cover,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || MediaQuery.disableAnimationsOf(context)) {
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
        return _buildPlaceholder(context);
      },
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final theme = Theme.of(context);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Container(
      width: double.infinity,
      height: 110,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.20),
            theme.colorScheme.surface,
          ],
        ),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: areAnimationsDisabled ? 1.0 : 0.65, end: 1.0),
        duration: areAnimationsDisabled
            ? Duration.zero
            : AppAnimationDuration.slow,
        curve: AppAnimationCurve.softBounce,
        builder: (context, scale, child) {
          return Transform.scale(scale: scale, child: child);
        },
        child: Icon(_programIcon, size: 48, color: theme.colorScheme.primary),
      ),
    );
  }

  Widget _buildProgramInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            program.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            program.difficulty.title,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          _ProgramInformationRow(
            icon: Icons.calendar_today_outlined,
            value: program.daysPerWeek,
            suffix: _strings.daysPerWeek,
          ),
          const SizedBox(height: 6),
          _ProgramInformationRow(
            icon: Icons.schedule_rounded,
            value: program.durationWeeks,
            suffix: _strings.week,
          ),
          const Spacer(),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: Text(
                  _strings.viewProgram,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Icons.arrow_forward_rounded,
                size: 16,
                color: theme.colorScheme.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData get _programIcon {
    switch (program.goal) {
      case WorkoutGoal.muscleGain:
        return Icons.fitness_center_rounded;

      case WorkoutGoal.fatLoss:
        return Icons.local_fire_department_rounded;

      case WorkoutGoal.strengthGain:
        return Icons.bolt_rounded;

      case WorkoutGoal.generalFitness:
        return Icons.sports_gymnastics_rounded;
    }
  }
}

class _ProgramInformationRow extends StatelessWidget {
  const _ProgramInformationRow({
    required this.icon,
    required this.value,
    required this.suffix,
  });

  final IconData icon;
  final int value;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Row(
      children: [
        Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Expanded(
          child: TweenAnimationBuilder<int>(
            tween: IntTween(begin: areAnimationsDisabled ? value : 0, end: value),
            duration: areAnimationsDisabled
                ? Duration.zero
                : AppAnimationDuration.achievement,
            curve: AppAnimationCurve.entrance,
            builder: (context, animatedValue, child) {
              return Text(
                '$animatedValue $suffix',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
