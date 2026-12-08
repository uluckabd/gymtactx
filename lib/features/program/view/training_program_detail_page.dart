import 'package:flutter/material.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/program/model/training_day.dart';
import 'package:gymtactx/features/program/model/training_program.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class TrainingProgramDetailPage extends StatelessWidget {
  const TrainingProgramDetailPage({
    super.key,
    required this.program,
    required this.memberName,
    this.onEdit,
  });

  static const _strings = AppStrings();

  final TrainingProgram program;
  final String memberName;
  final VoidCallback? onEdit;

  List<TrainingDay> get _days {
    if (program.trainingDays.isNotEmpty) {
      return program.trainingDays;
    }

    if (program.exercises.isEmpty) {
      return const [];
    }

    return [
      TrainingDay(id: 'day_1', dayNumber: 1, exercises: program.exercises),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final days = _days;

    return Scaffold(
      appBar: AppBar(title: Text(_strings.memberTrainingProgram)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSummary(context, days.length),

            const SizedBox(height: 20),

            for (final day in days)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _TrainingDayDetailCard(day: day),
              ),

            if (days.isEmpty) Center(child: Text(_strings.programEmptyDay)),
          ],
        ),
      ),
      bottomNavigationBar: onEdit == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(_strings.memberEditProgram),
                ),
              ),
            ),
    );
  }

  Widget _buildSummary(BuildContext context, int dayCount) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(memberName, style: theme.textTheme.titleLarge),

            const SizedBox(height: 6),

            Text(program.name, style: theme.textTheme.bodyMedium),

            const SizedBox(height: 4),

            Text(program.trainerName, style: theme.textTheme.bodySmall),

            const Divider(height: 28),

            Row(
              children: [
                Expanded(
                  child: _buildStat(
                    context,
                    value: program.durationWeeks,
                    label: _strings.programWeekLabel,
                  ),
                ),

                Expanded(
                  child: _buildStat(
                    context,
                    value: dayCount,
                    label: _strings.programDayLabel,
                  ),
                ),

                Expanded(
                  child: _buildStat(
                    context,
                    value: program.totalExerciseCount,
                    label: _strings.programExerciseLabel,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(
    BuildContext context, {
    required int value,
    required String label,
  }) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          '$value',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 4),

        Text(label, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

// Günlük antrenman programı kartı

class _TrainingDayDetailCard extends StatelessWidget {
  const _TrainingDayDetailCard({required this.day});

  static const _strings = AppStrings();

  final TrainingDay day;

  String get _muscleGroups {
    return day.exercises
        .map(
          (exercise) => exercise.muscleGroup?.title ?? exercise.category.title,
        )
        .toSet()
        .join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _strings.programDayTitle(day.dayNumber),
              style: theme.textTheme.titleMedium,
            ),

            const SizedBox(height: 6),

            Text(_muscleGroups, style: theme.textTheme.bodySmall),

            const Divider(),

            for (int i = 0; i < day.exercises.length; i++) ...[
              if (i > 0) const Divider(height: 1),

              _buildExerciseTile(context, day.exercises[i]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildExerciseTile(BuildContext context, Exercise exercise) {
    final theme = Theme.of(context);

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        Icons.fitness_center_outlined,
        color: theme.colorScheme.primary,
      ),
      title: Text(exercise.name, style: theme.textTheme.titleSmall),
      trailing: Text(
        _getExerciseSummary(exercise),
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  String _getExerciseSummary(Exercise exercise) {
    final sets = exercise.setCount ?? 1;

    if (exercise.durationUnit != null) {
      return '$sets × ${exercise.duration ?? 0} '
          '${exercise.durationUnit!.title}';
    }

    return '$sets × ${exercise.repetitionCount ?? 0}';
  }
}
