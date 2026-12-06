import 'package:flutter/widgets.dart';

import 'app_animation_curve.dart';
import 'app_animation_duration.dart';

Widget fadeInImageFrame(
  BuildContext context,
  Widget child,
  int? frame,
  bool wasSynchronouslyLoaded,
) {
  if (wasSynchronouslyLoaded || MediaQuery.disableAnimationsOf(context)) {
    return child;
  }

  return AnimatedOpacity(
    opacity: frame == null ? 0 : 1,
    duration: AppAnimationDuration.cardEntrance,
    curve: AppAnimationCurve.entrance,
    child: child,
  );
}
