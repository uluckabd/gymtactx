import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:gymtactx/features/workout/controller/workout_controller.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import '../model/workout_exercise.dart';
import 'workout_set_table.dart';

class ActiveExerciseCard extends StatefulWidget {
  const ActiveExerciseCard({
    super.key,
    required this.controller,
    required this.onVideoPressed,
  });

  final WorkoutController controller;
  final VoidCallback onVideoPressed;

  @override
  State<ActiveExerciseCard> createState() => _ActiveExerciseCardState();
}

class _ActiveExerciseCardState extends State<ActiveExerciseCard> {
  final _strings = const AppStrings();

  WorkoutController get controller => widget.controller;

  late _ActiveExerciseSnapshot _snapshot;
  bool _isSetCountSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _snapshot = _readSnapshot();
    controller.addListener(_handleControllerChange);
  }

  @override
  void didUpdateWidget(covariant ActiveExerciseCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != controller) {
      oldWidget.controller.removeListener(_handleControllerChange);
      controller.addListener(_handleControllerChange);
    }
    _snapshot = _readSnapshot();
  }

  _ActiveExerciseSnapshot _readSnapshot() {
    final exercise = controller.currentExercise;
    return _ActiveExerciseSnapshot(
      exercise: exercise,
      isPaused: controller.isPaused,
      isActive: controller.isActive,
      isFreeWorkout: controller.session.isFreeWorkout,
      restSeconds: exercise?.restSeconds,
      recommendation: exercise == null
          ? null
          : (
              exercise.recommendedSetCount,
              exercise.recommendedRepetitions,
              exercise.recommendedWeight,
              exercise.recommendedDurationSeconds,
              exercise.recommendedDistanceKm,
            ),
      sets: [
        if (exercise != null)
          for (final set in exercise.sets)
            (
              set.weight,
              set.repetitions,
              set.durationSeconds,
              set.distanceKm,
              set.isCompleted,
            ),
      ],
    );
  }

  void _handleControllerChange() {
    if (!mounted) return;
    final next = _readSnapshot();
    if (_snapshot.hasSameValuesAs(next)) return;
    setState(() => _snapshot = next);
  }

  @override
  void dispose() {
    controller.removeListener(_handleControllerChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exercise = controller.currentExercise;
    if (exercise == null) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: _buildDecoration(context),
      child: FadeSlideAnimation(
        key: ObjectKey(exercise),
        duration: AppAnimationDuration.pageTransition,
        beginOffset: const Offset(0.04, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(context, exercise),
            const SizedBox(height: 16),
            if (!controller.session.isFreeWorkout) ...[
              _buildRecommendation(context, exercise),
              const SizedBox(height: 16),
            ],
            _buildLogHeader(context, exercise),
            const SizedBox(height: 12),
            const Divider(),
            WorkoutSetTable(
              key: ObjectKey(exercise),
              controller: controller,
              workoutExercise: exercise,
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _buildDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      color: colorScheme.onSurface.withValues(alpha: 0.055),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: colorScheme.outline.withValues(alpha: 0.25)),
    );
  }

  Widget _buildHeader(BuildContext context, WorkoutExercise exercise) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.fitness_center, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                exercise.exercise.name,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                exercise.exercise.muscleGroup?.title ??
                    exercise.exercise.category.title,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        ScaleTapAnimation(
          pressedScale: 0.90,
          child: IconButton(
            onPressed: widget.onVideoPressed,
            icon: const Icon(Icons.play_circle_outline),
            color: theme.colorScheme.primary,
            tooltip: _strings.exerciseVideo,
          ),
        ),
      ],
    );
  }

  Widget _buildRecommendation(BuildContext context, WorkoutExercise exercise) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.assignment_turned_in_outlined,
                size: 18,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _strings.trainerRecommendation,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: colorScheme.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildRecommendationValues(exercise),
        ],
      ),
    );
  }

  Widget _buildRecommendationValues(WorkoutExercise exercise) {
    final isDistanceBased = exercise.recommendedDistanceKm > 0;

    final isDurationBased = exercise.recommendedDurationSeconds > 0;

    return Row(
      children: [
        Expanded(
          child: _RecommendedValue(
            value: '${exercise.recommendedSetCount}',
            title: _strings.set,
          ),
        ),
        Expanded(
          child: _RecommendedValue(
            value: isDurationBased || isDistanceBased
                ? '${exercise.recommendedDurationSeconds} '
                      '${_strings.second}'
                : '${exercise.recommendedRepetitions}',
            title: isDurationBased || isDistanceBased
                ? _strings.duration
                : _strings.repetition,
          ),
        ),
        Expanded(
          child: _RecommendedValue(
            value: isDistanceBased
                ? '${_formatNumber(exercise.recommendedDistanceKm)} '
                      '${_strings.kilometer}'
                : '${_formatNumber(exercise.recommendedWeight)} '
                      '${_strings.kilogram}',
            title: isDistanceBased ? _strings.kilometer : _strings.weight,
          ),
        ),
      ],
    );
  }

  Widget _buildLogHeader(BuildContext context, WorkoutExercise exercise) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.workoutLog,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ScaleTapAnimation(
          isEnabled: !controller.isPaused,
          pressedScale: 0.95,
          child: TextButton.icon(
            onPressed: controller.isPaused
                ? null
                : () => _handleSetCount(context),
            icon: const Icon(Icons.edit_outlined, size: 16),
            label: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppAnimationDuration.counter,
              child: Text(
                _strings.setCountLabel(exercise.setCount),
                key: ValueKey(exercise.setCount),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleSetCount(BuildContext context) async {
    if (_isSetCountSheetOpen || !mounted) return;

    final originalController = controller;
    final exercise = controller.currentExercise;

    if (exercise == null || !controller.isActive) return;

    _isSetCountSheetOpen = true;

    try {
      final count = await showModalBottomSheet<int>(
        context: context,
        builder: (context) {
          return _SetCountSheet(
            initialCount: exercise.setCount,
            minimumCount: _minimumSetCount(exercise),
          );
        },
      );

      if (count == null ||
          !context.mounted ||
          !identical(originalController, controller) ||
          !identical(exercise, controller.currentExercise) ||
          !controller.isActive) {
        return;
      }

      final success = controller.updateSetCount(count);

      if (!success) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(_strings.completedSetWarning)));
      }
    } finally {
      _isSetCountSheetOpen = false;
    }
  }

  int _minimumSetCount(WorkoutExercise exercise) {
    final lastCompletedIndex = exercise.sets.lastIndexWhere(
      (set) => set.isCompleted,
    );

    return lastCompletedIndex < 0 ? 1 : lastCompletedIndex + 1;
  }

  String _formatNumber(double value) {
    return value == value.truncateToDouble()
        ? value.toStringAsFixed(0)
        : value.toString().replaceFirst('.', ',');
  }
}

// Değişken model nesnelerinden bağımsız değer kopyaları.
class _ActiveExerciseSnapshot {
  const _ActiveExerciseSnapshot({
    required this.exercise,
    required this.isPaused,
    required this.isActive,
    required this.isFreeWorkout,
    required this.restSeconds,
    required this.recommendation,
    required this.sets,
  });

  final WorkoutExercise? exercise;
  final bool isPaused;
  final bool isActive;
  final bool isFreeWorkout;
  final int? restSeconds;
  final (int, int, double, int, double)? recommendation;
  final List<(double, int, int, double, bool)> sets;

  bool hasSameValuesAs(_ActiveExerciseSnapshot other) {
    return identical(exercise, other.exercise) &&
        isPaused == other.isPaused &&
        isActive == other.isActive &&
        isFreeWorkout == other.isFreeWorkout &&
        restSeconds == other.restSeconds &&
        recommendation == other.recommendation &&
        listEquals(sets, other.sets);
  }
}

class _RecommendedValue extends StatelessWidget {
  const _RecommendedValue({required this.value, required this.title});

  final String value;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: areAnimationsDisabled ? 1.0 : 0.85,
            end: 1.0,
          ),
          duration: areAnimationsDisabled
              ? Duration.zero
              : AppAnimationDuration.slow,
          curve: AppAnimationCurve.entrance,
          builder: (context, scale, child) {
            return Transform.scale(scale: scale, child: child);
          },
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _SetCountSheet extends StatefulWidget {
  const _SetCountSheet({
    required this.initialCount,
    required this.minimumCount,
  });

  final int initialCount;
  final int minimumCount;

  @override
  State<_SetCountSheet> createState() => _SetCountSheetState();
}

class _SetCountSheetState extends State<_SetCountSheet> {
  final _strings = const AppStrings();

  late int _count;

  final int _maximumCount = 30;

  @override
  void initState() {
    super.initState();

    _count = widget.initialCount;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _strings.editSetCount,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            _buildCounter(context),
            const SizedBox(height: 24),
            ScaleTapAnimation(
              pressedScale: 0.96,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop(_count);
                },
                child: Text(_strings.apply),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildCountTransition(
    Widget child,
    Animation<double> animation,
  ) {
    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.85, end: 1.0).animate(animation),
        child: child,
      ),
    );
  }

  Widget _buildCounter(BuildContext context) {
    final bool canDecrease = _count > widget.minimumCount;

    final bool canIncrease = _count < _maximumCount;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        ScaleTapAnimation(
          isEnabled: canDecrease,
          pressedScale: 0.90,
          child: IconButton.outlined(
            onPressed: canDecrease ? () => _changeCount(-1) : null,
            tooltip: _strings.decreaseSetCount,
            icon: const Icon(Icons.remove),
          ),
        ),

        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.counter,
          switchInCurve: AppAnimationCurve.entrance,
          switchOutCurve: AppAnimationCurve.exit,
          transitionBuilder: _buildCountTransition,
          child: Text(
            _strings.setsLabel(_count),
            key: ValueKey(_count),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),

        ScaleTapAnimation(
          isEnabled: canIncrease,
          pressedScale: 0.90,
          child: IconButton.outlined(
            onPressed: canIncrease ? () => _changeCount(1) : null,
            tooltip: _strings.increaseSetCount,
            icon: const Icon(Icons.add),
          ),
        ),
      ],
    );
  }

  void _changeCount(int difference) {
    setState(() {
      _count += difference;
    });
  }
}
