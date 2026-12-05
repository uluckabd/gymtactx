import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gymtactx/features/workout/controller/workout_controller_optimized.dart';

import '../../../product/language/app_strings.dart';
import '../model/workout_exercise.dart';

class WorkoutExerciseList extends StatefulWidget {
  const WorkoutExerciseList({super.key, required this.controller});

  final WorkoutController controller;

  @override
  State<WorkoutExerciseList> createState() => _WorkoutExerciseListState();
}

class _WorkoutExerciseListState extends State<WorkoutExerciseList> {
  final _strings = const AppStrings();

  WorkoutController get controller => widget.controller;

  late int _selectedIndex;

  late List<(WorkoutExercise, int, int, bool)> _exerciseStates;

  List<(WorkoutExercise, int, int, bool)> _getExerciseStates() {
    return controller.session.exercises.map((exercise) {
      return (
        exercise,
        exercise.completedSetCount,
        exercise.setCount,
        exercise.isCompleted,
      );
    }).toList();
  }

  @override
  void initState() {
    super.initState();

    _selectedIndex = controller.currentExerciseIndex;
    _exerciseStates = _getExerciseStates();

    controller.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant WorkoutExerciseList oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);

      controller.addListener(_handleControllerChanged);
    }

    _selectedIndex = controller.currentExerciseIndex;
    _exerciseStates = _getExerciseStates();
  }

  void _handleControllerChanged() {
    if (!mounted) return;

    final selectedIndex = controller.currentExerciseIndex;
    final exerciseStates = _getExerciseStates();

    if (_selectedIndex == selectedIndex &&
        listEquals(_exerciseStates, exerciseStates)) {
      return;
    }

    setState(() {
      _selectedIndex = selectedIndex;
      _exerciseStates = exerciseStates;
    });
  }

  @override
  void dispose() {
    controller.removeListener(_handleControllerChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
        final exercise = exercises[index];

        return _ExerciseListTile(
          key: ObjectKey(exercise),
          exercise: exercise,
          isSelected: _selectedIndex == index,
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
    super.key,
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
