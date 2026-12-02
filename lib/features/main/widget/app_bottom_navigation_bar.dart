import 'package:flutter/material.dart';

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

  static const double _barHeight = 82;
  static const double _buttonSize = 66;
  static const double _buttonElevation = 39;
  static const double _horizontalPadding = 12;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _horizontalPadding),
        child: SizedBox(
          height: _barHeight + _buttonElevation + 8,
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
      bottom: 8,
      height: _barHeight,
      child: CustomPaint(
        painter: _NavigationBarPainter(
          backgroundColor: theme.colorScheme.surface,
          borderColor: theme.colorScheme.outline,
        ),
      ),
    );
  }

  // Navigasyon butonları

  Widget _buildNavigationItems(BuildContext context) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 8,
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

    return Positioned(
      top: 0,
      child: Semantics(
        button: true,
        selected: isSelected,
        label: NavigationTab.workout.title,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: _buttonSize,
          height: _buttonSize,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.primary.withValues(
                  alpha: isSelected ? 0.30 : 0.12,
                ),
                blurRadius: isSelected ? 18 : 8,
                offset: const Offset(0, 4),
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
              child: Icon(
                Icons.fitness_center_rounded,
                size: 30,
                color: theme.colorScheme.onPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Antrenman yazısı ve seçili durum noktası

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
          Text(
            NavigationTab.workout.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 5),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? theme.colorScheme.primary
                  : Colors.transparent,
            ),
          ),
          const SizedBox(height: 12),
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

    const double cornerRadius = 24;
    const double notchWidth = 50;
    const double notchDepth = 35;

    final Path path = Path()
      ..moveTo(cornerRadius, 0)
      // Sol üst kenar
      ..lineTo(center - notchWidth, 0)
      // Sol kavis
      ..cubicTo(center - 34, 0, center - 42, notchDepth, center, notchDepth)
      // Sağ kavis
      ..cubicTo(center + 42, notchDepth, center + 34, 0, center + notchWidth, 0)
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
