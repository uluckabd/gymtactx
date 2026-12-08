import 'package:flutter/material.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class ProgramSelectedExerciseCard extends StatelessWidget {
  const ProgramSelectedExerciseCard({
    super.key,
    required this.exercise,
    required this.onEdit,
    required this.onRemove,
  });

  static const _strings = AppStrings();

  final Exercise exercise;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  String get _exerciseSummary {
    final sets = exercise.setCount ?? 1;

    final value = exercise.durationUnit != null
        ? '${exercise.duration ?? 0} ${exercise.durationUnit!.title}'
        : '${exercise.repetitionCount ?? 0} '
              '${_strings.programRepetitionCount}';

    return '$sets ${_strings.programSetCount} × $value';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          Icons.fitness_center_outlined,
          color: theme.colorScheme.primary,
        ),
      ),
      title: Text(exercise.name, style: theme.textTheme.titleSmall),
      subtitle: Text(_exerciseSummary, style: theme.textTheme.bodySmall),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: onEdit,
            tooltip: _strings.programEditExercise,
            icon: const Icon(Icons.edit_outlined, size: 20),
          ),

          IconButton(
            onPressed: onRemove,
            tooltip: _strings.programRemoveExercise,
            icon: Icon(
              Icons.close,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
