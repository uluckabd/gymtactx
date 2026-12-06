import 'package:flutter/widgets.dart';

Widget buildDigitTransition(Widget child, Animation<double> animation) {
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
