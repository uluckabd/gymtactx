import 'package:flutter/material.dart';
import 'package:gymtactx/features/program/controller/training_program_builder_controller.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class TrainingDaySelector extends StatelessWidget {
  const TrainingDaySelector({super.key, required this.controller});

  static const _strings = AppStrings();

  final TrainingProgramBuilderController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),

        const SizedBox(height: 8),

        _buildDayList(),
        _buildRemoveDayButton(context),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.programTrainingDays,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),

        TextButton.icon(
          onPressed: controller.addDay,
          icon: const Icon(Icons.add_circle_outline),
          label: Text(_strings.programAddDay),
        ),
      ],
    );
  }

  Widget _buildDayList() {
    return ListenableBuilder(
      listenable: Listenable.merge([
        controller.trainingDays,
        controller.selectedDayIndex,
      ]),
      builder: (context, child) {
        final days = controller.trainingDays.value;
        final selectedIndex = controller.selectedDayIndex.value;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (int index = 0; index < days.length; index++)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: _TrainingDayCard(
                    dayNumber: days[index].dayNumber,
                    exerciseCount: days[index].exerciseCount,
                    isSelected: selectedIndex == index,
                    onTap: () => controller.selectDay(index),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRemoveDayButton(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: controller.trainingDays,
      builder: (context, days, child) {
        if (days.length <= 1) {
          return const SizedBox.shrink();
        }

        return Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => _confirmRemoveDay(context),
            icon: const Icon(Icons.delete_outline),
            label: Text(_strings.programRemoveDay),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
          ),
        );
      },
    );
  }

  Future<void> _confirmRemoveDay(BuildContext context) async {
    final day = controller.selectedDay;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(_strings.programDayTitle(day.dayNumber)),
          content: Text(_strings.programRemoveDayConfirmation),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: Text(_strings.programRemoveDay),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) return;

    controller.removeDay(day.id);
  }
}

class _TrainingDayCard extends StatelessWidget {
  const _TrainingDayCard({
    required this.dayNumber,
    required this.exerciseCount,
    required this.isSelected,
    required this.onTap,
  });

  static const _strings = AppStrings();

  final int dayNumber;
  final int exerciseCount;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final foregroundColor = isSelected
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurface;

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: isSelected ? theme.colorScheme.primary : theme.colorScheme.surface,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              Text(
                _strings.programDayTitle(dayNumber),
                style: theme.textTheme.titleSmall?.copyWith(
                  color: foregroundColor,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                _strings.programExerciseCount(exerciseCount),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: foregroundColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
