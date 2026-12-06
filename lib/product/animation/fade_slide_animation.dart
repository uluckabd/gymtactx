import 'dart:async';

import 'package:flutter/material.dart';

import 'app_animation_curve.dart';
import 'app_animation_duration.dart';

class FadeSlideAnimation extends StatefulWidget {
  const FadeSlideAnimation({
    super.key,
    required this.child,
    this.duration = AppAnimationDuration.cardEntrance,
    this.delay = Duration.zero,
    this.beginOffset = const Offset(0, 0.08),
    this.curve = AppAnimationCurve.smooth,
  });

  final Widget child;
  final Duration duration;
  final Duration delay;
  final Offset beginOffset;
  final Curve curve;

  @override
  State<FadeSlideAnimation> createState() => _FadeSlideAnimationState();
}

class _FadeSlideAnimationState extends State<FadeSlideAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  Timer? _delayTimer;

  bool _hasStarted = false;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(vsync: this, duration: widget.duration);

    _fadeAnimation = CurveTween(
      curve: AppAnimationCurve.entrance,
    ).animate(_controller);

    _slideAnimation = Tween<Offset>(
      begin: widget.beginOffset,
      end: Offset.zero,
    ).animate(CurveTween(curve: widget.curve).animate(_controller));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.disableAnimationsOf(context)) {
      _cancelDelayTimer();
      _controller.value = 1;
      _hasStarted = true;
      return;
    }

    if (!_hasStarted) {
      _hasStarted = true;
      _startAnimation();
    }
  }

  void _cancelDelayTimer() {
    _delayTimer?.cancel();
    _delayTimer = null;
  }

  void _startAnimation() {
    _cancelDelayTimer();

    if (widget.delay <= Duration.zero) {
      _controller.forward();
      return;
    }

    _delayTimer = Timer(widget.delay, () {
      _delayTimer = null;

      if (!mounted) return;

      _controller.forward();
    });
  }

  @override
  void dispose() {
    _cancelDelayTimer();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(position: _slideAnimation, child: widget.child),
    );
  }
}
