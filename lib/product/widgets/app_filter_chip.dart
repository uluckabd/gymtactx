import 'package:flutter/material.dart';

import '../animation/app_animation_curve.dart';
import '../animation/app_animation_duration.dart';
import '../animation/scale_tap_animation.dart';

class AppFilterChip extends StatelessWidget {
  const AppFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    required this.unselectedOutline,
    this.radius = 24,
    this.labelStyle,
  });

  final Widget label;
  final bool selected;
  final VoidCallback onSelected;
  final Color unselectedOutline;
  final double radius;
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ScaleTapAnimation(
      pressedScale: 0.94,
      child: ChoiceChip(
        label: label,
        labelStyle: labelStyle,
        selected: selected,
        showCheckmark: false,
        selectedColor: scheme.primary,
        backgroundColor: scheme.surface,
        chipAnimationStyle: ChipAnimationStyle(
          selectAnimation: AnimationStyle(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppAnimationDuration.navigation,
            curve: AppAnimationCurve.smooth,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
        ),
        side: BorderSide(color: selected ? scheme.primary : unselectedOutline),
        onSelected: (_) => onSelected(),
      ),
    );
  }
}
