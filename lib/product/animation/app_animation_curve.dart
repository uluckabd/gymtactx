import 'package:flutter/animation.dart';

class AppAnimationCurve {
  const AppAnimationCurve._();

  static const Curve standard = Curves.easeInOut;

  static const Curve entrance = Curves.easeOutCubic;

  static const Curve exit = Curves.easeInCubic;

  static const Curve smooth = Cubic(0.16, 1.0, 0.3, 1.0);

  static const Curve softBounce = Cubic(0.2, 1.3, 0.6, 1.0);

  static const Curve linear = Curves.linear;

  static const Curve emphasized = Curves.easeInOutCubic;
}
