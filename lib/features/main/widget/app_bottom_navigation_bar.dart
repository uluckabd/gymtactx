import 'package:flutter/material.dart';
import 'package:gymtactx/features/main/widget/navigation_bar_item.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';
import 'package:gymtactx/product/navigation/app_navigation_tab.dart';

class AppBottomNavigationBar<T extends AppNavigationTab>
    extends StatelessWidget {
  AppBottomNavigationBar({
    super.key,
    required this.tabs,
    required this.centerTab,
    required this.selectedTab,
    required this.onTabSelected,
  }) : assert(tabs.length == 5),
       assert(tabs[2] == centerTab);

  final List<T> tabs;
  final T centerTab;
  final T selectedTab;
  final ValueChanged<T> onTabSelected;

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
              _buildCenterButton(context),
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

  // Dinamik navigasyon butonları

  Widget _buildNavigationItems(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      height: _barHeight,
      child: Row(
        children: [
          for (final tab in tabs)
            if (tab == centerTab)
              Expanded(child: _buildCenterLabel(context))
            else
              _buildNavigationItem(tab),
        ],
      ),
    );
  }

  Widget _buildNavigationItem(T tab) {
    return Expanded(
      child: NavigationBarItem(
        tab: tab,
        isSelected: selectedTab == tab,
        onTap: () => onTabSelected(tab),
      ),
    );
  }

  // Dinamik yükseltilmiş merkez butonu

  Widget _buildCenterButton(BuildContext context) {
    final theme = Theme.of(context);

    final bool isSelected = selectedTab == centerTab;

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Positioned(
      top: 0,
      child: Semantics(
        button: true,
        selected: isSelected,
        label: centerTab.title,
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
                onTap: () => onTabSelected(centerTab),
                child: AnimatedScale(
                  scale: isSelected ? 1.10 : 1.0,
                  duration: areAnimationsDisabled
                      ? Duration.zero
                      : AppAnimationDuration.navigation,
                  curve: AppAnimationCurve.smooth,
                  child: Icon(
                    isSelected ? centerTab.selectedIcon : centerTab.icon,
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

  // Dinamik merkez butonu yazısı

  Widget _buildCenterLabel(BuildContext context) {
    final theme = Theme.of(context);

    final bool isSelected = selectedTab == centerTab;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onTabSelected(centerTab),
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
              centerTab.title,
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
