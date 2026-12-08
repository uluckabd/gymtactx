import 'package:flutter/material.dart';
import 'package:gymtactx/features/program/controller/training_program_builder_controller.dart';
import 'package:gymtactx/features/program/model/training_day.dart';
import 'package:gymtactx/features/program/model/training_program.dart';
import 'package:gymtactx/features/program/model/training_program_template.dart';
import 'package:gymtactx/features/program/widget/training_program_builder.dart';
import 'package:gymtactx/product/constants/program_icons.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class TrainingProgramTemplateDetailPage extends StatefulWidget {
  const TrainingProgramTemplateDetailPage({super.key, required this.template});

  final TrainingProgramTemplate template;

  @override
  State<TrainingProgramTemplateDetailPage> createState() =>
      _TrainingProgramTemplateDetailPageState();
}

class _TrainingProgramTemplateDetailPageState
    extends State<TrainingProgramTemplateDetailPage> {
  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _spacing = 16;

  late final TrainingProgramBuilderController _controller;

  @override
  void initState() {
    super.initState();

    _controller = TrainingProgramBuilderController();

    if (widget.template.program.totalExerciseCount > 0) {
      _controller.loadProgram(widget.template.program);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.template.name)),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(_padding),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildProgramSummary(),

              const SizedBox(height: _spacing),

              TrainingProgramBuilder(controller: _controller),
            ],
          ),
        ),
      ),
      bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom == 0
          ? _buildSaveButton()
          : null,
    );
  }

  // Program bilgi kartı

  Widget _buildProgramSummary() {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  ProgramIcons.resolve(widget.template.iconKey),
                  color: theme.colorScheme.primary,
                  size: 36,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.template.name,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.template.description,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const Divider(height: 28),

            _buildProgramStatistics(),
          ],
        ),
      ),
    );
  }

  // Dinamik program istatistikleri

  Widget _buildProgramStatistics() {
    return ValueListenableBuilder<List<TrainingDay>>(
      valueListenable: _controller.trainingDays,
      builder: (context, days, child) {
        return Row(
          children: [
            _buildStatistic(
              widget.template.program.durationWeeks,
              _strings.templateDurationLabel,
            ),

            _buildStatistic(
              days.where((day) => !day.isEmpty).length,
              _strings.templateTrainingDaysLabel,
            ),

            _buildStatistic(
              _controller.totalExerciseCount,
              _strings.templateExerciseCountLabel,
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatistic(int value, String title) {
    final theme = Theme.of(context);

    return Expanded(
      child: Column(
        children: [
          Text(
            value.toString(),
            style: theme.textTheme.headlineSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  // Kaydet butonu

  Widget _buildSaveButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: ValueListenableBuilder<List<TrainingDay>>(
          valueListenable: _controller.trainingDays,
          builder: (context, days, child) {
            return SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                onPressed: _controller.totalExerciseCount > 0
                    ? _saveTemplate
                    : null,
                icon: const Icon(Icons.check),
                label: Text(_strings.templateSaveChanges),
              ),
            );
          },
        ),
      ),
    );
  }

  // Programı kaydet

  void _saveTemplate() {
    final validDays = _controller.trainingDays.value
        .where((day) => !day.isEmpty)
        .toList();

    if (validDays.isEmpty) return;

    final updatedDays = List<TrainingDay>.generate(
      validDays.length,
      (index) => validDays[index].copyWith(dayNumber: index + 1),
    );

    final previousProgram = widget.template.program;

    final updatedProgram = TrainingProgram(
      id: previousProgram.id,
      name: previousProgram.name,
      trainerName: previousProgram.trainerName,
      durationWeeks: previousProgram.durationWeeks,
      goal: _controller.selectedGoal.value,
      trainingDays: List.unmodifiable(updatedDays),
      exercises: List.unmodifiable(updatedDays.expand((day) => day.exercises)),
    );

    final updatedTemplate = widget.template.copyWith(program: updatedProgram);

    Navigator.of(context).pop(updatedTemplate);
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }
}
