import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../controller/workout_controller.dart';
import '../model/workout_exercise.dart';

class WorkoutExerciseList extends StatelessWidget {
  const WorkoutExerciseList({super.key, required this.controller});

  final WorkoutController controller;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(12),
          decoration: _buildDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 12),
              _buildExerciseList(),
            ],
          ),
        );
      },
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

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.exerciseList,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Text(
          '${controller.session.completedExerciseCount}/'
          '${controller.session.exerciseCount}',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildExerciseList() {
    final exercises = controller.session.exercises;

    return Column(
      children: List.generate(exercises.length, (index) {
        return _ExerciseListTile(
          exercise: exercises[index],
          isSelected: controller.currentExerciseIndex == index,
          onTap: () {
            controller.selectExercise(index);
          },
        );
      }),
    );
  }
}

class _ExerciseListTile extends StatelessWidget {
  const _ExerciseListTile({
    required this.exercise,
    required this.isSelected,
    required this.onTap,
  });

  final WorkoutExercise exercise;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: isSelected
            ? colorScheme.primary.withValues(alpha: 0.08)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: ListTile(
          onTap: onTap,
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          leading: _buildStatusIcon(context),
          title: Text(
            exercise.exercise.name,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface),
          ),
          trailing: _buildTrailing(context),
        ),
      ),
    );
  }

  Widget _buildStatusIcon(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Icon(
      exercise.isCompleted ? Icons.check_circle : Icons.radio_button_unchecked,
      size: 20,
      color: exercise.isCompleted || isSelected
          ? colorScheme.primary
          : colorScheme.outline,
    );
  }

  Widget _buildTrailing(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${exercise.completedSetCount}/${exercise.setCount}',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(width: 6),
        Icon(
          Icons.chevron_right,
          size: 20,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ],
    );
  }
}
