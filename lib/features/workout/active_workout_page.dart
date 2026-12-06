import 'package:flutter/material.dart';
import 'package:gymtactx/features/workout/controller/workout_controller.dart';
import 'package:gymtactx/features/workout/view/workout_summary_page.dart';
import 'package:gymtactx/features/workout/widget/active_exercise_card.dart';
import 'package:gymtactx/features/workout/widget/personal_record_celebration.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/app_page_transition.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../product/language/app_strings.dart';
import 'widget/workout_progress_card.dart';
import 'widget/rest_timer_card.dart';
import 'widget/workout_exercise_list.dart';
import 'widget/workout_tools.dart';

class ActiveWorkoutPage extends StatefulWidget {
  const ActiveWorkoutPage({super.key, required this.controller});

  final WorkoutController controller;

  @override
  State<ActiveWorkoutPage> createState() => _ActiveWorkoutPageState();
}

class _ActiveWorkoutPageState extends State<ActiveWorkoutPage> {
  WorkoutController get controller => widget.controller;

  final _strings = const AppStrings();

  final double _padding = 16;
  final double _spacing = 16;

  bool _recordDialogOpen = false;
  bool _recordCheckScheduled = false;
  bool _isFinishingWorkout = false;

  @override
  void initState() {
    super.initState();
    controller.addListener(_handlePersonalRecord);
    _handlePersonalRecord();
  }

  @override
  void didUpdateWidget(covariant ActiveWorkoutPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != controller) {
      oldWidget.controller.removeListener(_handlePersonalRecord);
      controller.addListener(_handlePersonalRecord);
      _handlePersonalRecord();
    }
  }

  @override
  void dispose() {
    controller.removeListener(_handlePersonalRecord);
    super.dispose();
  }

  void _handlePersonalRecord() {
    if (!mounted ||
        _recordDialogOpen ||
        _recordCheckScheduled ||
        controller.pendingPersonalRecord == null) {
      return;
    }

    _recordCheckScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _recordCheckScheduled = false;
      if (!mounted || _recordDialogOpen) return;
      _showPendingPersonalRecord();
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  Future<void> _showPendingPersonalRecord() async {
    if (!mounted ||
        _recordDialogOpen ||
        !controller.session.isOngoing ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    final record = controller.consumePersonalRecord();
    if (record == null) return;

    _recordDialogOpen = true;
    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => PersonalRecordCelebration(record: record),
      );
    } finally {
      _recordDialogOpen = false;
      if (mounted) _handlePersonalRecord();
    }
  }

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
            FadeSlideAnimation(child: _buildWorkoutHeader(context)),

            SizedBox(height: _spacing),

            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval,
              child: WorkoutProgressCard(controller: controller),
            ),

            SizedBox(height: _spacing),

            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 2,
              child: _buildExerciseNavigation(context),
            ),

            SizedBox(height: _spacing),

            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 3,
              child: ActiveExerciseCard(
                controller: controller,
                onVideoPressed: () => _handleVideo(context),
              ),
            ),

            RestTimerCard(controller: controller),

            SizedBox(height: _spacing),

            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 3,
              child: WorkoutExerciseList(controller: controller),
            ),

            SizedBox(height: _spacing),

            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 3,
              child: WorkoutTools(controller: controller),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorkoutHeader(BuildContext context) {
    return _WorkoutSelectionBuilder<bool>(
      controller: controller,
      select: (controller) => controller.isPaused,
      builder: (context, isPaused) {
        return Row(
          children: [
            Expanded(child: _buildWorkoutStatus(context, isPaused)),
            _buildPauseButton(context, isPaused),
            const SizedBox(width: 8),
            _buildFinishButton(context),
          ],
        );
      },
    );
  }

  Widget _buildWorkoutStatus(BuildContext context, bool isPaused) {
    final theme = Theme.of(context);

    final Color color = isPaused ? Colors.orange : theme.colorScheme.primary;

    final Duration duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppAnimationDuration.normal;

    return Row(
      children: [
        AnimatedContainer(
          duration: duration,
          curve: AppAnimationCurve.smooth,
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            boxShadow: [
              BoxShadow(
                color: color.withValues(alpha: 0.35),
                blurRadius: 6,
                spreadRadius: 1,
              ),
            ],
          ),
        ),

        const SizedBox(width: 8),

        Flexible(
          child: AnimatedSwitcher(
            duration: duration,
            switchInCurve: AppAnimationCurve.entrance,
            switchOutCurve: AppAnimationCurve.exit,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  ...previousChildren.map(
                    (child) =>
                        IgnorePointer(child: ExcludeSemantics(child: child)),
                  ),
                  if (currentChild != null) currentChild,
                ],
              );
            },
            child: Text(
              isPaused ? _strings.workoutPaused : _strings.workoutActive,
              key: ValueKey(isPaused),
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPauseButton(BuildContext context, bool isPaused) {
    final colorScheme = Theme.of(context).colorScheme;

    return ScaleTapAnimation(
      pressedScale: 0.92,
      child: IconButton(
        onPressed: _handlePause,
        style: IconButton.styleFrom(
          backgroundColor: colorScheme.onSurface.withValues(alpha: 0.08),
          foregroundColor: colorScheme.primary,
        ),
        icon: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.normal,
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: ScaleTransition(scale: animation, child: child),
            );
          },
          child: Icon(
            isPaused ? Icons.play_arrow : Icons.pause,
            key: ValueKey(isPaused),
          ),
        ),
      ),
    );
  }

  Widget _buildFinishButton(BuildContext context) {
    return ScaleTapAnimation(
      pressedScale: 0.96,
      child: ElevatedButton(
        onPressed: () => _handleFinish(context),
        child: Text(_strings.finishWorkout),
      ),
    );
  }

  Widget _buildExerciseNavigation(BuildContext context) {
    return _WorkoutSelectionBuilder<
      ({int index, int total, bool canGoPrevious, bool canGoNext})
    >(
      controller: controller,
      select: (controller) => (
        index: controller.currentExerciseIndex + 1,
        total: controller.session.exerciseCount,
        canGoPrevious: controller.canGoPrevious,
        canGoNext: controller.canGoNext,
      ),
      builder: (context, selection) {
        final theme = Theme.of(context);

        final int currentIndex = selection.index;

        final int totalExercises = selection.total;

        return Row(
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppAnimationDuration.normal,
                switchInCurve: AppAnimationCurve.entrance,
                switchOutCurve: AppAnimationCurve.exit,
                layoutBuilder: (currentChild, previousChildren) {
                  return Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      ...previousChildren.map(
                        (child) => IgnorePointer(
                          child: ExcludeSemantics(child: child),
                        ),
                      ),
                      if (currentChild != null) currentChild,
                    ],
                  );
                },
                child: Text(
                  '${_strings.movementCount} '
                  '$currentIndex / $totalExercises',
                  key: ValueKey('$currentIndex/$totalExercises'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            _buildNavigationButton(
              context: context,
              icon: Icons.chevron_left,
              onPressed: selection.canGoPrevious
                  ? controller.previousExercise
                  : null,
            ),

            const SizedBox(width: 8),

            _buildNavigationButton(
              context: context,
              icon: Icons.chevron_right,
              onPressed: selection.canGoNext ? controller.nextExercise : null,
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

    return ScaleTapAnimation(
      enabled: onPressed != null,
      pressedScale: 0.92,
      child: IconButton(
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: colorScheme.onSurface.withValues(alpha: 0.08),
          foregroundColor: colorScheme.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: Icon(icon),
      ),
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
    if (_isFinishingWorkout || !mounted) return;

    final activeController = controller;
    final session = activeController.session;

    if (session.completedSetCount == 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_strings.minimumCompletedSet)));
      return;
    }

    _isFinishingWorkout = true;

    try {
      final confirmed = await _showFinishDialog(context);

      if (confirmed != true ||
          !context.mounted ||
          !identical(activeController, controller)) {
        return;
      }

      final success = activeController.finishWorkout();

      if (!success) return;

      final route = AppPageTransition<bool>(
        page: WorkoutSummaryPage(session: session),
      );

      final saved = await Navigator.of(context).push<bool>(route);

      await route.completed;

      if (saved == true &&
          context.mounted &&
          identical(activeController, controller)) {
        Navigator.of(context).pop(true);
      }
    } finally {
      _isFinishingWorkout = false;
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

// Controller bildirimlerini yalnızca seçilen değer değiştiğinde UI'a yansıtır.
class _WorkoutSelectionBuilder<T> extends StatefulWidget {
  const _WorkoutSelectionBuilder({
    required this.controller,
    required this.select,
    required this.builder,
  });

  final WorkoutController controller;
  final T Function(WorkoutController) select;
  final Widget Function(BuildContext, T) builder;

  @override
  State<_WorkoutSelectionBuilder<T>> createState() =>
      _WorkoutSelectionBuilderState<T>();
}

class _WorkoutSelectionBuilderState<T>
    extends State<_WorkoutSelectionBuilder<T>> {
  late T _selection;

  @override
  void initState() {
    super.initState();
    _selection = widget.select(widget.controller);
    widget.controller.addListener(_handleChange);
  }

  @override
  void didUpdateWidget(covariant _WorkoutSelectionBuilder<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleChange);
      widget.controller.addListener(_handleChange);
    }
    _selection = widget.select(widget.controller);
  }

  void _handleChange() {
    if (!mounted) return;
    final next = widget.select(widget.controller);
    if (next == _selection) return;

    setState(() => _selection = next);
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _selection);

  @override
  void dispose() {
    widget.controller.removeListener(_handleChange);
    super.dispose();
  }
}
