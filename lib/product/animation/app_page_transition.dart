import 'package:flutter/material.dart';

import 'app_animation_curve.dart';
import 'app_animation_duration.dart';

class AppPageTransition<T> extends PageRouteBuilder<T> {
  AppPageTransition({
    required Widget page,
    Duration duration = AppAnimationDuration.pageTransition,
    Offset beginOffset = const Offset(0.06, 0),
    super.settings,
  }) : super(
         transitionDuration: duration,
         reverseTransitionDuration: AppAnimationDuration.normal,
         pageBuilder: (context, animation, secondaryAnimation) {
           return page;
         },
         transitionsBuilder: (context, animation, secondaryAnimation, child) {
           if (MediaQuery.disableAnimationsOf(context)) {
             return child;
           }

           final Animation<double> fadeAnimation = animation.drive(
             CurveTween(curve: AppAnimationCurve.entrance),
           );
           if (beginOffset == Offset.zero) {
             return FadeTransition(opacity: fadeAnimation, child: child);
           }

           final Animation<Offset> slideAnimation = animation.drive(
             Tween<Offset>(
               begin: beginOffset,
               end: Offset.zero,
             ).chain(CurveTween(curve: AppAnimationCurve.smooth)),
           );

           return FadeTransition(
             opacity: fadeAnimation,
             child: SlideTransition(position: slideAnimation, child: child),
           );
         },
       );
}
