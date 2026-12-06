import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gymtactx/features/workout/controller/workout_controller_optimized.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../model/workout_exercise.dart';
import '../model/workout_set.dart';

class WorkoutSetTable extends StatelessWidget {
  const WorkoutSetTable({
    super.key,
    required this.controller,
    required this.workoutExercise,
  });

  final WorkoutController controller;
  final WorkoutExercise workoutExercise;

  final _strings = const AppStrings();

  bool get _isDurationBased => workoutExercise.recommendedDurationSeconds > 0;

  bool get _isDistanceBased => workoutExercise.recommendedDistanceKm > 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildTableHeader(context),
        const SizedBox(height: 8),
        ListView.builder(
          shrinkWrap: true,
          primary: false,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: workoutExercise.setCount,
          itemBuilder: (context, index) {
            final int delayIndex = index > 4 ? 4 : index;

            return FadeSlideAnimation(
              key: ObjectKey(workoutExercise.sets[index]),
              delay: AppAnimationDuration.staggerInterval * delayIndex,
              child: _buildSetRow(index),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTableHeader(BuildContext context) {
    final style = Theme.of(context).textTheme.bodySmall;

    return Row(
      children: [
        _buildHeaderCell(_strings.set, style, flex: 2),
        _buildHeaderCell(_strings.previous, style, flex: 3),
        _buildHeaderCell(_firstValueTitle, style, flex: 3),
        _buildHeaderCell(_secondValueTitle, style, flex: 3),
        _buildHeaderCell(_strings.done, style, flex: 2),
      ],
    );
  }

  Widget _buildHeaderCell(String title, TextStyle? style, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Text(title, textAlign: TextAlign.center, style: style),
    );
  }

  Widget _buildSetRow(int index) {
    return _WorkoutSetRow(
      key: ObjectKey(workoutExercise.sets[index]),
      controller: controller,
      workoutSet: workoutExercise.sets[index],
      previousSet: controller.getPreviousSet(
        exercise: workoutExercise,
        setIndex: index,
      ),
      index: index,
      isDurationBased: _isDurationBased,
      isDistanceBased: _isDistanceBased,
    );
  }

  String get _firstValueTitle {
    if (_isDistanceBased) {
      return _strings.kilometer.toUpperCase();
    }

    return _strings.weightUnit;
  }

  String get _secondValueTitle {
    if (_isDurationBased || _isDistanceBased) {
      return _strings.second;
    }

    return _strings.repetition;
  }
}

class _WorkoutSetRow extends StatefulWidget {
  const _WorkoutSetRow({
    super.key,
    required this.controller,
    required this.workoutSet,
    required this.index,
    required this.isDurationBased,
    required this.isDistanceBased,
    this.previousSet,
  });
  final WorkoutSet? previousSet;
  final WorkoutController controller;
  final WorkoutSet workoutSet;

  final int index;
  final bool isDurationBased;
  final bool isDistanceBased;

  @override
  State<_WorkoutSetRow> createState() => _WorkoutSetRowState();
}

class _WorkoutSetRowState extends State<_WorkoutSetRow> {
  final _strings = const AppStrings();

  late final TextEditingController _firstController;
  late final TextEditingController _secondController;

  WorkoutSet get _set => widget.workoutSet;

  @override
  void initState() {
    super.initState();

    _firstController = TextEditingController(text: _initialFirstValue);

    _secondController = TextEditingController(text: _initialSecondValue);
  }

  @override
  void dispose() {
    _firstController.dispose();
    _secondController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.normal,
      curve: AppAnimationCurve.entrance,
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: _set.isCompleted
            ? colorScheme.primary.withValues(alpha: 0.10)
            : Colors.transparent,
      ),
      child: Row(
        children: [
          _buildSetNumber(),
          _buildPreviousRecord(),
          _buildFirstInput(),
          _buildSecondInput(),
          _buildCompleteButton(context),
        ],
      ),
    );
  }

  Widget _buildSetNumber() {
    return Expanded(
      flex: 2,
      child: Text('${widget.index + 1}', textAlign: TextAlign.center),
    );
  }

  Widget _buildPreviousRecord() {
    return Expanded(
      flex: 3,
      child: Text(
        _previousRecordText,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }

  String get _previousRecordText {
    final previousSet = widget.previousSet;

    if (previousSet == null) {
      return _strings.noPreviousRecord;
    }

    if (widget.isDistanceBased) {
      return '${_formatNumber(previousSet.distanceKm)} '
          '${_strings.kilometer}\n'
          '${previousSet.durationSeconds} '
          '${_strings.second}';
    }

    if (widget.isDurationBased) {
      return '${previousSet.durationSeconds} '
          '${_strings.second}';
    }

    return '${_formatNumber(previousSet.weight)}'
        '×${previousSet.repetitions}';
  }

  String _formatNumber(double value) {
    if (value == value.truncateToDouble()) {
      return value.toStringAsFixed(0);
    }

    return value.toStringAsFixed(1);
  }

  Widget _buildFirstInput() {
    return Expanded(
      flex: 3,
      child: _SetInput(
        controller: _firstController,
        allowDecimal: true,
        enabled: !_set.isCompleted && !widget.controller.isPaused,
        onChanged: _handleFirstValue,
      ),
    );
  }

  Widget _buildSecondInput() {
    return Expanded(
      flex: 3,
      child: _SetInput(
        controller: _secondController,
        enabled: !_set.isCompleted && !widget.controller.isPaused,
        onChanged: _handleSecondValue,
      ),
    );
  }

  Widget _buildCompleteButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final bool isCompleted = _set.isCompleted;
    final bool isPaused = widget.controller.isPaused;

    final Duration duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppAnimationDuration.normal;

    return Expanded(
      flex: 2,
      child: Padding(
        padding: const EdgeInsets.only(left: 4),
        child: ScaleTapAnimation(
          enabled: !isPaused,
          pressedScale: 0.88,
          child: IconButton(
            onPressed: isPaused ? null : _handleCompletion,
            tooltip: isCompleted ? _strings.undoSet : _strings.completeSet,
            style: IconButton.styleFrom(
              backgroundColor: isCompleted
                  ? colorScheme.primary
                  : colorScheme.onSurface.withValues(alpha: 0.10),
              foregroundColor: isCompleted
                  ? colorScheme.onPrimary
                  : colorScheme.onSurfaceVariant,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              minimumSize: const Size(34, 38),
              padding: EdgeInsets.zero,
              animationDuration: duration,
            ),
            icon: AnimatedSwitcher(
              duration: duration,
              switchInCurve: AppAnimationCurve.entrance,
              switchOutCurve: AppAnimationCurve.exit,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(
                    scale: Tween<double>(
                      begin: 0.60,
                      end: 1.0,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Icon(
                isCompleted ? Icons.check_circle : Icons.check,
                key: ValueKey(isCompleted),
                size: 20,
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _handleFirstValue(String value) {
    final parsedValue = double.tryParse(value.replaceAll(',', '.'));

    if (parsedValue == null) {
      return;
    }

    if (widget.isDistanceBased) {
      widget.controller.updateDistance(widget.index, parsedValue);
    } else {
      widget.controller.updateWeight(widget.index, parsedValue);
    }
  }

  void _handleSecondValue(String value) {
    final parsedValue = int.tryParse(value);

    if (parsedValue == null) {
      return;
    }

    if (widget.isDurationBased || widget.isDistanceBased) {
      widget.controller.updateDuration(widget.index, parsedValue);
    } else {
      widget.controller.updateRepetitions(widget.index, parsedValue);
    }
  }

  void _handleCompletion() {
    if (!_set.isCompleted && !_hasValidInputs) {
      _showInvalidValueMessage();
      return;
    }

    final bool wasCompleted = _set.isCompleted;

    FocusScope.of(context).unfocus();

    final success = widget.controller.toggleSetCompletion(widget.index);

    if (!success) {
      _showInvalidValueMessage();
      return;
    }

    if (!wasCompleted) {
      HapticFeedback.mediumImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  bool get _hasValidInputs {
    final firstValue = double.tryParse(
      _firstController.text.replaceAll(',', '.'),
    );

    final secondValue = int.tryParse(_secondController.text);

    if (firstValue == null ||
        !firstValue.isFinite ||
        firstValue < 0 ||
        secondValue == null ||
        secondValue <= 0) {
      return false;
    }

    return true;
  }

  void _showInvalidValueMessage() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(_strings.invalidSetValues)));
  }

  String get _initialFirstValue {
    final value = widget.isDistanceBased ? _set.distanceKm : _set.weight;

    return value == value.truncateToDouble()
        ? value.toStringAsFixed(0)
        : value.toString();
  }

  String get _initialSecondValue {
    if (widget.isDurationBased || widget.isDistanceBased) {
      return '${_set.durationSeconds}';
    }

    return '${_set.repetitions}';
  }
}

class _SetInput extends StatelessWidget {
  const _SetInput({
    required this.controller,
    required this.onChanged,
    required this.enabled,
    this.allowDecimal = false,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  final bool enabled;
  final bool allowDecimal;
  static final RegExp _decimalPattern = RegExp(r'[0-9.,]');
  static final RegExp _integerPattern = RegExp(r'[0-9]');

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: SizedBox(
        height: 40,
        child: TextField(
          controller: controller,
          enabled: enabled,
          onChanged: onChanged,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.numberWithOptions(decimal: allowDecimal),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
              allowDecimal ? _decimalPattern : _integerPattern,
            ),
          ],
          style: Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: colorScheme.onSurface),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: colorScheme.onSurface.withValues(alpha: 0.07),
            contentPadding: const EdgeInsets.symmetric(
              vertical: 10,
              horizontal: 2,
            ),
          ),
        ),
      ),
    );
  }
}
