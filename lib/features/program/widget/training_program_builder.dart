import 'package:flutter/material.dart';
import 'package:gymtactx/features/program/controller/training_program_builder_controller.dart';
import 'package:gymtactx/features/program/widget/program_goal_selector.dart';
import 'package:gymtactx/features/program/widget/program_selected_exercises.dart';
import 'package:gymtactx/features/program/widget/training_day_selector.dart';

class TrainingProgramBuilder extends StatelessWidget {
  const TrainingProgramBuilder({super.key, required this.controller});

  static const double _spacing = 20;

  final TrainingProgramBuilderController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ProgramGoalSelector(controller: controller),

        const SizedBox(height: _spacing),

        TrainingDaySelector(controller: controller),

        const SizedBox(height: _spacing),

        ProgramSelectedExercises(controller: controller),
      ],
    );
  }
}
