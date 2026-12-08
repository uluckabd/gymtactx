import 'package:flutter/material.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/program/controller/training_program_builder_controller.dart';
import 'package:gymtactx/features/program/widget/program_exercise_editor.dart';
import 'package:gymtactx/features/program/widget/program_exercise_picker_sheet.dart';
import 'package:gymtactx/features/program/widget/program_selected_exercise_card.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class ProgramSelectedExercises extends StatelessWidget {
  const ProgramSelectedExercises({super.key, required this.controller});

  static const _strings = AppStrings();

  final TrainingProgramBuilderController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        controller.trainingDays,
        controller.selectedDayIndex,
      ]),
      builder: (context, child) {
        final day = controller.selectedDay;

        final muscleGroups = day.exercises
            .map(
              (exercise) =>
                  exercise.muscleGroup?.title ?? exercise.category.title,
            )
            .toSet()
            .join(' · ');

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _strings.programDayExercises(day.dayNumber),
                  style: Theme.of(context).textTheme.titleLarge,
                ),

                const SizedBox(height: 6),

                Text(
                  day.isEmpty
                      ? _strings.programNoExerciseSelected
                      : muscleGroups,
                  style: Theme.of(context).textTheme.bodySmall,
                ),

                const Divider(),

                if (day.isEmpty)
                  _buildEmptyState(context)
                else
                  for (int i = 0; i < day.exercises.length; i++) ...[
                    if (i > 0) const Divider(height: 1),

                    ProgramSelectedExerciseCard(
                      key: ValueKey(day.exercises[i].id),
                      exercise: day.exercises[i],
                      onEdit: () {
                        _editExercise(context, day.exercises[i]);
                      },
                      onRemove: () {
                        controller.removeExercise(day.exercises[i].id);
                      },
                    ),
                  ],

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      ProgramExercisePickerSheet.show(
                        context,
                        controller: controller,
                      );
                    },
                    icon: const Icon(Icons.add_circle_outline),
                    label: Text(_strings.programAddExercise),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _editExercise(BuildContext context, Exercise exercise) async {
    final dayId = controller.selectedDay.id;

    final updatedExercise = await ProgramExerciseEditor.show(
      context,
      exercise: exercise,
    );

    if (!context.mounted ||
        updatedExercise == null ||
        controller.selectedDay.id != dayId) {
      return;
    }

    controller.updateExercise(updatedExercise);
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: Column(
            children: [
              Icon(
                Icons.playlist_add,
                size: 36,
                color: theme.colorScheme.onSurfaceVariant,
              ),

              const SizedBox(height: 12),

              Text(
                _strings.programEmptyDay,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
