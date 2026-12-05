import 'package:flutter/material.dart';

import 'app_animation_curve.dart';
import 'app_animation_duration.dart';

class ScaleTapAnimation extends StatefulWidget {
  const ScaleTapAnimation({
    super.key,
    required this.child,
    this.pressedScale = 0.95,
    this.enabled = true,
  }) : assert(pressedScale > 0 && pressedScale <= 1);

  final Widget child;
  final double pressedScale;
  final bool enabled;

  @override
  State<ScaleTapAnimation> createState() => _ScaleTapAnimationState();
}

class _ScaleTapAnimationState extends State<ScaleTapAnimation> {
  final ValueNotifier<bool> _isPressed = ValueNotifier<bool>(false);

  final Set<int> _activePointers = {};

  void _handlePointerDown(PointerDownEvent event) {
    _activePointers.add(event.pointer);
    _isPressed.value = true;
  }

  void _handlePointerEnd(PointerEvent event) {
    _activePointers.remove(event.pointer);
    _isPressed.value = _activePointers.isNotEmpty;
  }

  void _resetPressedState() {
    _activePointers.clear();
    _isPressed.value = false;
  }

  @override
  void didUpdateWidget(covariant ScaleTapAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!widget.enabled) {
      _resetPressedState();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.disableAnimationsOf(context)) {
      _resetPressedState();
    }
  }

  @override
  void dispose() {
    _activePointers.clear();
    _isPressed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    final bool animationEnabled = widget.enabled && !animationsDisabled;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: animationEnabled ? _handlePointerDown : null,
      onPointerUp: animationEnabled ? _handlePointerEnd : null,
      onPointerCancel: animationEnabled ? _handlePointerEnd : null,
      child: ValueListenableBuilder<bool>(
        valueListenable: _isPressed,
        child: widget.child,
        builder: (context, isPressed, child) {
          return AnimatedScale(
            scale: animationEnabled && isPressed ? widget.pressedScale : 1.0,
            duration: animationEnabled
                ? AppAnimationDuration.buttonPress
                : Duration.zero,
            curve: AppAnimationCurve.entrance,
            child: child,
          );
        },
      ),
    );
  }
}
