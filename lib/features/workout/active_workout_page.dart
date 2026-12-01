import 'package:flutter/material.dart';

import '../../product/language/app_strings.dart';
import 'controller/workout_controller.dart';
import 'widget/workout_progress_card.dart';
import 'widget/active_exercise_card.dart';
import 'widget/rest_timer_card.dart';
import 'widget/workout_exercise_list.dart';
import 'widget/workout_tools.dart';
import 'workout_summary_page.dart';

class ActiveWorkoutPage extends StatelessWidget {
  const ActiveWorkoutPage({super.key, required this.controller});

  final WorkoutController controller;

  final _strings = const AppStrings();

  final double _padding = 16;
  final double _spacing = 16;

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildBody(context));
  }

  AppBar _buildAppBar() {
    return AppBar(title: Text(_strings.workout));
  }

  Widget _buildBody(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(_padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildWorkoutHeader(context),
            SizedBox(height: _spacing),

            WorkoutProgressCard(controller: controller),
            SizedBox(height: _spacing),

            _buildExerciseNavigation(context),
            SizedBox(height: _spacing),

            ActiveExerciseCard(
              controller: controller,
              onVideoPressed: () => _handleVideo(context),
            ),

            RestTimerCard(controller: controller),
            SizedBox(height: _spacing),

            WorkoutExerciseList(controller: controller),
            SizedBox(height: _spacing),

            WorkoutTools(controller: controller),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutHeader(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        return Row(
          children: [
            Expanded(child: _buildWorkoutStatus(context)),
            _buildPauseButton(context),
            const SizedBox(width: 8),
            _buildFinishButton(context),
          ],
        );
      },
    );
  }

  Widget _buildWorkoutStatus(BuildContext context) {
    final theme = Theme.of(context);

    final color = controller.isPaused
        ? Colors.orange
        : theme.colorScheme.primary;

    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            controller.isPaused
                ? _strings.workoutPaused
                : _strings.workoutActive,
            style: theme.textTheme.bodySmall?.copyWith(color: color),
          ),
        ),
      ],
    );
  }

  Widget _buildPauseButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return IconButton(
      onPressed: _handlePause,
      style: IconButton.styleFrom(
        backgroundColor: colorScheme.onSurface.withValues(alpha: 0.08),
        foregroundColor: colorScheme.primary,
      ),
      icon: Icon(controller.isPaused ? Icons.play_arrow : Icons.pause),
    );
  }

  Widget _buildFinishButton(BuildContext context) {
    return ElevatedButton(
      onPressed: () => _handleFinish(context),
      child: Text(_strings.finishWorkout),
    );
  }

  Widget _buildExerciseNavigation(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        final theme = Theme.of(context);

        return Row(
          children: [
            Expanded(
              child: Text(
                '${_strings.movementCount} '
                '${controller.currentExerciseIndex + 1} / '
                '${controller.session.exerciseCount}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            _buildNavigationButton(
              context: context,
              icon: Icons.chevron_left,
              onPressed: controller.canGoPrevious
                  ? controller.previousExercise
                  : null,
            ),
            const SizedBox(width: 8),
            _buildNavigationButton(
              context: context,
              icon: Icons.chevron_right,
              onPressed: controller.canGoNext ? controller.nextExercise : null,
            ),
          ],
        );
      },
    );
  }

  Widget _buildNavigationButton({
    required BuildContext context,
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return IconButton(
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: colorScheme.onSurface.withValues(alpha: 0.08),
        foregroundColor: colorScheme.primary,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      icon: Icon(icon),
    );
  }

  void _handlePause() {
    if (controller.isPaused) {
      controller.resumeWorkout();
    } else {
      controller.pauseWorkout();
    }
  }

  Future<void> _handleFinish(BuildContext context) async {
    final session = controller.session;

    if (session.completedSetCount == 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_strings.minimumCompletedSet)));

      return;
    }

    final confirmed = await _showFinishDialog(context);

    if (confirmed != true || !context.mounted) {
      return;
    }

    final success = controller.finishWorkout();

    if (!success) {
      return;
    }

    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (context) {
          return WorkoutSummaryPage(session: session);
        },
      ),
    );

    if (saved == true && context.mounted) {
      Navigator.of(context).pop(true);
    }
  }

  Future<bool?> _showFinishDialog(BuildContext context) {
    final session = controller.session;

    final remaining = session.totalSetCount - session.completedSetCount;

    return showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(_strings.finishWorkout),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_strings.finishWorkoutConfirmation),
              const SizedBox(height: 16),
              Text(
                '${_strings.completedSets}: '
                '${session.completedSetCount}',
              ),
              const SizedBox(height: 8),
              Text(
                '${_strings.remainingSets}: $remaining',
                style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                  color: remaining > 0
                      ? Theme.of(dialogContext).colorScheme.error
                      : Theme.of(dialogContext).colorScheme.primary,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(false);
              },
              child: Text(_strings.continueWorkout),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(dialogContext).pop(true);
              },
              child: Text(_strings.finishWorkout),
            ),
          ],
        );
      },
    );
  }

  void _handleVideo(BuildContext context) {
    final exercise = controller.currentExercise;

    if (exercise == null) {
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  exercise.exercise.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.play_circle_outline,
                        size: 64,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(_strings.exerciseVideo),
              ],
            ),
          ),
        );
      },
    );
  }
}
