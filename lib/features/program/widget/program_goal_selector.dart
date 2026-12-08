import 'package:flutter/material.dart';
import 'package:gymtactx/features/program/controller/training_program_builder_controller.dart';
import 'package:gymtactx/features/program_requests/model/program_request_goal.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class ProgramGoalSelector extends StatelessWidget {
  const ProgramGoalSelector({super.key, required this.controller});

  static const _strings = AppStrings();

  final TrainingProgramBuilderController controller;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ProgramRequestGoal>(
      valueListenable: controller.selectedGoal,
      builder: (context, goal, child) {
        return DropdownButtonFormField<ProgramRequestGoal>(
          value: goal,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: _strings.programRequestGoal,
            prefixIcon: const Icon(Icons.flag_outlined),
          ),
          items: ProgramRequestGoal.values.map((item) {
            return DropdownMenuItem(value: item, child: Text(_getLabel(item)));
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              controller.changeGoal(value);
            }
          },
        );
      },
    );
  }

  String _getLabel(ProgramRequestGoal goal) {
    switch (goal) {
      case ProgramRequestGoal.weightLoss:
        return _strings.programGoalWeightLoss;

      case ProgramRequestGoal.muscleGain:
        return _strings.programGoalMuscleGain;

      case ProgramRequestGoal.strengthGain:
        return _strings.programGoalStrengthGain;

      case ProgramRequestGoal.endurance:
        return _strings.programGoalEndurance;

      case ProgramRequestGoal.generalFitness:
        return _strings.programGoalGeneralFitness;
    }
  }
}
