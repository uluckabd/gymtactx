import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';
import 'package:gymtactx/product/navigation/app_navigation_tab.dart';

class NavigationBarItem extends StatelessWidget {
  const NavigationBarItem({
    super.key,
    required this.tab,
    required this.isSelected,
    required this.onTap,
  });

  final AppNavigationTab tab;
  final bool isSelected;
  final VoidCallback onTap;

  static const double _iconSize = 22;
  static const double _selectedScale = 1.13;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final Color itemColor = isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.onSurfaceVariant;

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildAnimatedIcon(itemColor, areAnimationsDisabled),
              const SizedBox(height: 3),
              _buildAnimatedLabel(context, itemColor, areAnimationsDisabled),
              const SizedBox(height: 7),
            ],
          ),
        ),
      ),
    );
  }

  // Animasyonlu navigasyon ikonu

  Widget _buildAnimatedIcon(Color itemColor, bool areAnimationsDisabled) {
    return ScaleTapAnimation(
      pressedScale: 0.93,
      child: AnimatedScale(
        scale: isSelected ? _selectedScale : 1.0,
        duration: areAnimationsDisabled
            ? Duration.zero
            : AppAnimationDuration.navigation,
        curve: AppAnimationCurve.smooth,
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: itemColor),
          duration: areAnimationsDisabled
              ? Duration.zero
              : AppAnimationDuration.navigation,
          curve: AppAnimationCurve.standard,
          builder: (context, color, child) {
            return Icon(
              isSelected ? tab.selectedIcon : tab.icon,
              color: color,
              size: _iconSize,
            );
          },
        ),
      ),
    );
  }

  // Animasyonlu navigasyon yazısı

  Widget _buildAnimatedLabel(
    BuildContext context,
    Color itemColor,
    bool areAnimationsDisabled,
  ) {
    final theme = Theme.of(context);

    return AnimatedDefaultTextStyle(
      duration: areAnimationsDisabled
          ? Duration.zero
          : AppAnimationDuration.navigation,
      curve: AppAnimationCurve.standard,
      style: (theme.textTheme.labelSmall ?? const TextStyle()).copyWith(
        color: itemColor,
        fontSize: 10,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      child: Text(tab.title, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}
