import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';
import '../controller/notification_controller.dart';

class NotificationBell extends StatefulWidget {
  const NotificationBell({super.key, required this.onTap});

  final VoidCallback? onTap;

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell>
    with SingleTickerProviderStateMixin {
  final AppStrings _strings = const AppStrings();

  final NotificationController _controller = AppSession.shared.notifications;

  late final AnimationController _animationController;
  late final Animation<double> _shakeAnimation;

  late int _unreadCount;

  @override
  void initState() {
    super.initState();

    _unreadCount = _controller.unreadCount;

    _animationController = AnimationController(
      vsync: this,
      duration: AppAnimationDuration.achievement,
    );

    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0, end: 0.05), weight: 15),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.05, end: -0.05),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: -0.05, end: 0.035),
        weight: 20,
      ),
      TweenSequenceItem(
        tween: Tween<double>(begin: 0.035, end: -0.02),
        weight: 20,
      ),
      TweenSequenceItem(tween: Tween<double>(begin: -0.02, end: 0), weight: 25),
    ]).animate(_animationController);

    _controller.addListener(_handleNotificationChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.disableAnimationsOf(context)) {
      _animationController.reset();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ScaleTapAnimation(
      pressedScale: 0.90,
      isEnabled: widget.onTap != null,
      child: IconButton(
        onPressed: widget.onTap,
        tooltip: _strings.notifications,
        icon: Badge(
          isLabelVisible: _unreadCount > 0,
          backgroundColor: theme.colorScheme.primary,
          textColor: theme.colorScheme.onPrimary,
          label: _buildAnimatedCount(context),
          child: RotationTransition(
            turns: _shakeAnimation,
            alignment: Alignment.topCenter,
            child: Icon(
              Icons.notifications_none_rounded,
              color: theme.colorScheme.primary,
              size: 26,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnimatedCount(BuildContext context) {
    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    final String label = _unreadCount > 99 ? '99+' : '$_unreadCount';

    return AnimatedSwitcher(
      duration: areAnimationsDisabled
          ? Duration.zero
          : AppAnimationDuration.normal,
      switchInCurve: AppAnimationCurve.entrance,
      switchOutCurve: AppAnimationCurve.exit,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.65, end: 1.0).animate(animation),
            child: child,
          ),
        );
      },
      child: Text(label, key: ValueKey(label)),
    );
  }

  void _handleNotificationChanged() {
    final int newCount = _controller.unreadCount;

    if (!mounted || newCount == _unreadCount) {
      return;
    }

    final bool hasNewNotification = newCount > _unreadCount;

    setState(() {
      _unreadCount = newCount;
    });

    if (hasNewNotification &&
        TickerMode.of(context) &&
        !MediaQuery.disableAnimationsOf(context)) {
      _animationController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleNotificationChanged);
    _animationController.dispose();
    super.dispose();
  }
}
