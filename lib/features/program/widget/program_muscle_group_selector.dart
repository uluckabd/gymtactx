import 'package:flutter/material.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/program/controller/training_program_builder_controller.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class ProgramMuscleGroupSelector extends StatelessWidget {
  const ProgramMuscleGroupSelector({super.key, required this.controller});

  static const _strings = AppStrings();

  final TrainingProgramBuilderController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.programSelectMuscleGroup,
          style: theme.textTheme.titleMedium,
        ),

        const SizedBox(height: 12),

        ListenableBuilder(
          listenable: Listenable.merge([
            controller.selectedMuscleGroup,
            controller.selectedCategory,
          ]),
          builder: (context, child) {
            final selectedMuscle = controller.selectedMuscleGroup.value;

            final selectedCategory = controller.selectedCategory.value;

            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final muscle in MuscleGroup.values)
                  ChoiceChip(
                    label: Text(muscle.title),
                    selected:
                        selectedCategory == ExerciseCategory.strength &&
                        selectedMuscle == muscle,
                    onSelected: (selected) {
                      if (selected) {
                        controller.changeMuscleGroup(muscle);
                      }
                    },
                  ),

                for (final category in ExerciseCategory.values)
                  if (category != ExerciseCategory.strength)
                    ChoiceChip(
                      label: Text(category.title),
                      selected: selectedCategory == category,
                      onSelected: (selected) {
                        if (selected) {
                          controller.changeCategory(category);
                        }
                      },
                    ),
              ],
            );
          },
        ),
      ],
    );
  }
}
