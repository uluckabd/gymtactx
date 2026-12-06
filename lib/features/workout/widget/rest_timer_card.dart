import 'package:flutter/material.dart';
import 'package:gymtactx/features/workout/controller/workout_controller.dart';

import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';

class RestTimerCard extends StatefulWidget {
  const RestTimerCard({super.key, required this.controller});

  final WorkoutController controller;

  @override
  State<RestTimerCard> createState() => _RestTimerCardState();
}

class _RestTimerCardState extends State<RestTimerCard> {
  final _strings = const AppStrings();

  final double _padding = 16;
  final double _ringSize = 112;

  final int _warningSeconds = 10;

  int _totalRestSeconds = 0;
  int _remainingSeconds = 0;

  bool _isResting = false;

  WorkoutController get _controller => widget.controller;

  bool get _hasReachedRestWarningThreshold => _remainingSeconds <= _warningSeconds;

  double get _progress {
    if (_totalRestSeconds <= 0) {
      return 0;
    }

    return (_remainingSeconds / _totalRestSeconds).clamp(0.0, 1.0).toDouble();
  }

  @override
  void initState() {
    super.initState();

    _synchronizeTimer();
    _controller.addListener(_handleControllerChanged);
  }

  @override
  void didUpdateWidget(covariant RestTimerCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_handleControllerChanged);

      _isResting = false;
      _totalRestSeconds = 0;

      _synchronizeTimer();

      _controller.addListener(_handleControllerChanged);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);

    super.dispose();
  }

  void _handleControllerChanged() {
    if (!mounted) return;

    final bool isResting = _controller.isResting;
    final int remaining = _controller.remainingRestSeconds;

    if (_isResting == isResting && _remainingSeconds == remaining) {
      return;
    }

    setState(_synchronizeTimer);
  }

  void _synchronizeTimer() {
    final bool isResting = _controller.isResting;

    final int remaining = _controller.remainingRestSeconds;

    if (isResting) {
      if (!_isResting || remaining > _totalRestSeconds) {
        _totalRestSeconds = remaining;
      }
    } else {
      _totalRestSeconds = 0;
    }

    _isResting = isResting;
    _remainingSeconds = remaining;
  }

  @override
  Widget build(BuildContext context) {
    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return AnimatedSize(
      duration: areAnimationsDisabled
          ? Duration.zero
          : AppAnimationDuration.normal,
      curve: AppAnimationCurve.smooth,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: areAnimationsDisabled
            ? Duration.zero
            : AppAnimationDuration.normal,
        switchInCurve: AppAnimationCurve.entrance,
        switchOutCurve: AppAnimationCurve.exit,
        layoutBuilder: (currentChild, previousChildren) {
          return Stack(
            alignment: Alignment.topCenter,
            children: [
              ...previousChildren.map((child) => IgnorePointer(child: child)),
              if (currentChild != null) currentChild,
            ],
          );
        },
        child: _isResting
            ? _buildTimerCard(context)
            : const SizedBox.shrink(key: ValueKey('hidden')),
      ),
    );
  }

  // Dinlenme kartı

  Widget _buildTimerCard(BuildContext context) {
    final Color color = _getTimerColor(context);

    return Padding(
      key: const ValueKey('resting'),
      padding: const EdgeInsets.only(top: 16),
      child: AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppAnimationDuration.normal,
        curve: AppAnimationCurve.smooth,
        padding: EdgeInsets.all(_padding),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.65)),
        ),
        child: Column(
          children: [
            _buildHeader(context),
            const SizedBox(height: 20),
            _buildCountdownRing(context),
            const SizedBox(height: 20),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  Color _getTimerColor(BuildContext context) {
    return _hasReachedRestWarningThreshold ? Colors.orange : Theme.of(context).colorScheme.primary;
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getTimerColor(context);

    return Row(
      children: [
        Icon(Icons.timer_outlined, color: color, size: 26),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            _strings.restTimer,
            style: theme.textTheme.titleSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // Dairesel geri sayım

  Widget _buildCountdownRing(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getTimerColor(context);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);
    final backgroundColor = theme.colorScheme.onSurface.withValues(alpha: 0.10);

    final progress = _progress;

    return SizedBox(
      width: _ringSize,
      height: _ringSize,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: progress, end: progress),
              duration: areAnimationsDisabled
                  ? Duration.zero
                  : AppAnimationDuration.slow,
              curve: AppAnimationCurve.linear,
              builder: (context, progress, child) {
                return CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 7,
                  strokeCap: StrokeCap.round,
                  backgroundColor: backgroundColor,
                  color: color,
                );
              },
            ),
          ),
          _buildAnimatedTime(context),
        ],
      ),
    );
  }

  static Widget _buildDigitTransition(
    Widget child,
    Animation<double> animation,
  ) {
    return ClipRect(
      child: FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.4),
            end: Offset.zero,
          ).animate(animation),
          child: child,
        ),
      ),
    );
  }

  // Kronometre rakam animasyonu

  Widget _buildAnimatedTime(BuildContext context) {
    final theme = Theme.of(context);

    final style = theme.textTheme.headlineSmall?.copyWith(
      color: _getTimerColor(context),
      fontWeight: FontWeight.bold,
    );

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    final String time = _formattedRestTime;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(time.length, (index) {
          final String character = time[index];
          if (character == ':' || areAnimationsDisabled) {
            return Text(character, style: style);
          }

          return AnimatedSwitcher(
            duration: areAnimationsDisabled
                ? Duration.zero
                : AppAnimationDuration.counter,
            switchInCurve: AppAnimationCurve.entrance,
            switchOutCurve: AppAnimationCurve.exit,
            transitionBuilder: _buildDigitTransition,
            child: Text(character, key: ValueKey(character), style: style),
          );
        }),
      ),
    );
  }

  // Dinlenme kontrol butonları

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: ScaleTapAnimation(
            pressedScale: 0.94,
            child: OutlinedButton(
              onPressed: () {
                _controller.adjustRestTime(-15);
              },
              child: Text(_strings.reduceRestTime),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ScaleTapAnimation(
            pressedScale: 0.94,
            child: OutlinedButton(
              onPressed: () {
                _controller.adjustRestTime(15);
              },
              child: Text(_strings.increaseRestTime),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ScaleTapAnimation(
            pressedScale: 0.96,
            child: ElevatedButton(
              onPressed: _controller.skipRest,
              child: Text(_strings.skip),
            ),
          ),
        ),
      ],
    );
  }

  String get _formattedRestTime {
    final int remaining = _remainingSeconds < 0 ? 0 : _remainingSeconds;

    final int minutes = remaining ~/ 60;
    final int seconds = remaining % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
}
