import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../model/navigation_tab.dart';
import 'navigation_bar_item.dart';

class AppBottomNavigationBar extends StatelessWidget {
  const AppBottomNavigationBar({
    super.key,
    required this.selectedTab,
    required this.onTabSelected,
  });

  final NavigationTab selectedTab;
  final ValueChanged<NavigationTab> onTabSelected;

  static const double _barHeight = 56;
  static const double _buttonSize = 54;
  static const double _buttonElevation = 28;
  static const double _horizontalPadding = 12;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
        child: SizedBox(
          height: _barHeight + _buttonElevation,
          child: Stack(
            alignment: Alignment.topCenter,
            children: [
              _buildBackground(context),
              _buildNavigationItems(context),
              _buildWorkoutButton(context),
            ],
          ),
        ),
      ),
    );
  }

  // Navigasyon arka planı

  Widget _buildBackground(BuildContext context) {
    final theme = Theme.of(context);

    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: _barHeight,
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _NavigationBarPainter(
            backgroundColor: theme.colorScheme.surface,
            borderColor: theme.colorScheme.outline,
          ),
        ),
      ),
    );
  }

  // Navigasyon butonları

  Widget _buildNavigationItems(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: _barHeight,
      child: Row(
        children: [
          _buildNavigationItem(NavigationTab.home),
          _buildNavigationItem(NavigationTab.statistics),

          Expanded(child: _buildWorkoutLabel(context)),

          _buildNavigationItem(NavigationTab.explore),
          _buildNavigationItem(NavigationTab.profile),
        ],
      ),
    );
  }

  Widget _buildNavigationItem(NavigationTab tab) {
    return Expanded(
      child: NavigationBarItem(
        tab: tab,
        isSelected: selectedTab == tab,
        onTap: () => onTabSelected(tab),
      ),
    );
  }

  // Yükseltilmiş antrenman butonu

  Widget _buildWorkoutButton(BuildContext context) {
    final theme = Theme.of(context);

    final bool isSelected = selectedTab == NavigationTab.workout;

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Positioned(
      top: 0,
      child: Semantics(
        button: true,
        selected: isSelected,
        label: NavigationTab.workout.title,
        child: ScaleTapAnimation(
          pressedScale: 0.93,
          child: AnimatedContainer(
            duration: areAnimationsDisabled
                ? Duration.zero
                : AppAnimationDuration.navigation,
            curve: AppAnimationCurve.smooth,
            width: _buttonSize,
            height: _buttonSize,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: theme.colorScheme.primary.withValues(
                    alpha: isSelected ? 0.35 : 0.08,
                  ),
                  blurRadius: isSelected ? 16 : 5,
                  spreadRadius: isSelected ? 1 : 0,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () {
                  onTabSelected(NavigationTab.workout);
                },
                child: AnimatedScale(
                  scale: isSelected ? 1.10 : 1.0,
                  duration: areAnimationsDisabled
                      ? Duration.zero
                      : AppAnimationDuration.navigation,
                  curve: AppAnimationCurve.smooth,
                  child: Icon(
                    Icons.fitness_center_rounded,
                    size: 25,
                    color: theme.colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Antrenman yazısı

  Widget _buildWorkoutLabel(BuildContext context) {
    final theme = Theme.of(context);

    final bool isSelected = selectedTab == NavigationTab.workout;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        onTabSelected(NavigationTab.workout);
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          AnimatedDefaultTextStyle(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppAnimationDuration.navigation,
            curve: AppAnimationCurve.standard,
            style: (theme.textTheme.labelSmall ?? const TextStyle()).copyWith(
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
            child: Text(
              NavigationTab.workout.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 7),
        ],
      ),
    );
  }
}

// Kavisli navigasyon çubuğunun çizimi

class _NavigationBarPainter extends CustomPainter {
  const _NavigationBarPainter({
    required this.backgroundColor,
    required this.borderColor,
  });

  final Color backgroundColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final double center = size.width / 2;
    final double height = size.height;

    const double cornerRadius = 18;
    const double notchWidth = 40;
    const double notchDepth = 30;

    final Path path = Path()
      ..moveTo(cornerRadius, 0)
      // Sol üst kenar
      ..lineTo(center - notchWidth, 0)
      // Sol kavis
      ..cubicTo(center - 27, 0, center - 34, notchDepth, center, notchDepth)
      // Sağ kavis
      ..cubicTo(center + 34, notchDepth, center + 27, 0, center + notchWidth, 0)
      // Sağ üst köşe
      ..lineTo(size.width - cornerRadius, 0)
      ..quadraticBezierTo(size.width, 0, size.width, cornerRadius)
      // Sağ alt köşe
      ..lineTo(size.width, height - cornerRadius)
      ..quadraticBezierTo(size.width, height, size.width - cornerRadius, height)
      // Sol alt köşe
      ..lineTo(cornerRadius, height)
      ..quadraticBezierTo(0, height, 0, height - cornerRadius)
      // Sol üst köşe
      ..lineTo(0, cornerRadius)
      ..quadraticBezierTo(0, 0, cornerRadius, 0)
      ..close();

    final Paint backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final Paint borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..isAntiAlias = true;

    canvas.drawPath(path, backgroundPaint);
    canvas.drawPath(path, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _NavigationBarPainter oldDelegate) {
    return oldDelegate.backgroundColor != backgroundColor ||
        oldDelegate.borderColor != borderColor;
  }
}
