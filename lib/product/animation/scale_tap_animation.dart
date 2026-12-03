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
  bool _isPressed = false;

  void _updatePressedState(bool value) {
    if (_isPressed == value) {
      return;
    }

    setState(() {
      _isPressed = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    if (!widget.enabled || animationsDisabled) {
      return widget.child;
    }

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) {
        _updatePressedState(true);
      },
      onPointerUp: (_) {
        _updatePressedState(false);
      },
      onPointerCancel: (_) {
        _updatePressedState(false);
      },
      child: AnimatedScale(
        scale: _isPressed ? widget.pressedScale : 1.0,
        duration: AppAnimationDuration.buttonPress,
        curve: AppAnimationCurve.entrance,
        child: widget.child,
      ),
    );
  }
}
