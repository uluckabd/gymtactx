import 'dart:math';

import 'package:flutter/material.dart';
import 'package:gymtactx/features/program/controller/training_program_builder_controller.dart';
import 'package:gymtactx/features/program/model/training_program.dart';
import 'package:gymtactx/features/program/widget/training_program_builder.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class TrainingProgramEditorPage extends StatefulWidget {
  const TrainingProgramEditorPage({
    super.key,
    required this.memberId,
    required this.memberName,
    required this.gymId,
    required this.coachId,
    required this.trainerName,
    this.existingProgram,
  });

  final String memberId;
  final String memberName;
  final String gymId;
  final String coachId;
  final String trainerName;

  final TrainingProgram? existingProgram;

  @override
  State<TrainingProgramEditorPage> createState() =>
      _TrainingProgramEditorPageState();
}

class _TrainingProgramEditorPageState extends State<TrainingProgramEditorPage> {
  static const _strings = AppStrings();
  static const double _spacing = 20;

  final _controller = TrainingProgramBuilderController();

  late final ValueNotifier<int> _durationWeeks;

  bool get _isEditing => widget.existingProgram != null;

  @override
  void initState() {
    super.initState();

    _durationWeeks = ValueNotifier<int>(
      widget.existingProgram?.durationWeeks ?? 4,
    );

    final program = widget.existingProgram;

    if (program != null) {
      _controller.loadProgram(program);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? _strings.memberEditProgram
              : _strings.memberCreateProgram,
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            _buildMemberHeader(context),

            const SizedBox(height: _spacing),

            _buildDurationSelector(),

            const SizedBox(height: _spacing),

            TrainingProgramBuilder(controller: _controller),
          ],
        ),
      ),
      bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
          ? null
          : _buildSaveButton(),
    );
  }

  // Üye bilgisi

  Widget _buildMemberHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        leading: Icon(Icons.person_outline, color: theme.colorScheme.primary),
        title: Text(widget.memberName, style: theme.textTheme.titleMedium),
        subtitle: Text(_strings.memberTrainingProgram),
      ),
    );
  }

  // Program süresi

  Widget _buildDurationSelector() {
    return ValueListenableBuilder<int>(
      valueListenable: _durationWeeks,
      builder: (context, weeks, child) {
        final options = <int>{4, 8, 12, weeks}.toList()..sort();

        return DropdownButtonFormField<int>(
          value: weeks,
          decoration: InputDecoration(
            labelText: _strings.memberProgramDuration,
            prefixIcon: const Icon(Icons.calendar_month),
          ),
          items: [
            for (final option in options)
              DropdownMenuItem(
                value: option,
                child: Text(_strings.memberProgramWeeks(option)),
              ),
          ],
          onChanged: (value) {
            if (value != null) {
              _durationWeeks.value = value;
            }
          },
        );
      },
    );
  }

  // Kaydet butonu

  Widget _buildSaveButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: _saveProgram,
          icon: const Icon(Icons.check_circle_outline),
          label: Text(
            _isEditing ? _strings.programSaveChanges : _strings.programSave,
          ),
        ),
      ),
    );
  }

  // Programı oluşturma ve güncelleme

  void _saveProgram() {
    if (_controller.totalExerciseCount == 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_strings.programEmptyWarning)));

      return;
    }

    final days = _controller.trainingDays.value
        .where((day) => !day.isEmpty)
        .toList();

    final normalizedDays = [
      for (int i = 0; i < days.length; i++) days[i].copyWith(dayNumber: i + 1),
    ];

    final program = TrainingProgram(
      id: widget.existingProgram?.id ?? _generateProgramId(),
      gymId: widget.gymId,
      coachId: widget.coachId,
      memberId: widget.memberId,
      name: widget.existingProgram?.name ?? _strings.memberTrainingProgram,
      trainerName: widget.trainerName,
      durationWeeks: _durationWeeks.value,
      goal: _controller.selectedGoal.value,
      trainingDays: List.unmodifiable(normalizedDays),
      exercises: List.unmodifiable(
        normalizedDays.expand((day) => day.exercises),
      ),
    );

    Navigator.of(context).pop(program);
  }

  String _generateProgramId() {
    final random = Random.secure();

    final value = List.generate(
      16,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();

    return 'program_$value';
  }

  @override
  void dispose() {
    _controller.dispose();
    _durationWeeks.dispose();
    super.dispose();
  }
}
