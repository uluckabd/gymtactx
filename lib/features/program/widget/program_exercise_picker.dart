import 'package:flutter/material.dart';
import 'package:gymtactx/features/program/controller/training_program_builder_controller.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class ProgramExercisePicker extends StatelessWidget {
  const ProgramExercisePicker({super.key, required this.controller});

  static const _strings = AppStrings();

  final TrainingProgramBuilderController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        controller.trainingDays,
        controller.selectedDayIndex,
        controller.selectedMuscleGroup,
        controller.selectedCategory,
        controller.catalog,
      ]),
      builder: (context, child) {
        final exercises = controller.availableExercises;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, exercises.length),

            const SizedBox(height: 12),

            if (exercises.isEmpty)
              Center(child: Text(_strings.programNoExercises))
            else
              Card(
                child: Column(
                  children: [
                    for (int index = 0; index < exercises.length; index++) ...[
                      if (index > 0) const Divider(height: 1),

                      ListTile(
                        leading: const Icon(Icons.fitness_center_outlined),
                        title: Text(exercises[index].name),
                        trailing: IconButton(
                          onPressed:
                              controller.containsExercise(exercises[index].id)
                              ? null
                              : () => controller.addExercise(exercises[index]),
                          icon: Icon(
                            controller.containsExercise(exercises[index].id)
                                ? Icons.check_circle_outline
                                : Icons.add_circle_outline,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, int count) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.programAvailableExercises,
            style: theme.textTheme.titleMedium,
          ),
        ),

        Text(
          _strings.programExerciseCount(count),
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
