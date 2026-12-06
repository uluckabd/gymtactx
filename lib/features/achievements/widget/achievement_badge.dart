import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';

import '../model/achievement.dart';

class AchievementBadge extends StatelessWidget {
  const AchievementBadge({
    super.key,
    required this.achievement,
    this.size = 100,
  });

  final Achievement achievement;
  final double size;

  @override
  Widget build(BuildContext context) {
    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      key: ValueKey(achievement.id),
      tween: Tween<double>(
        begin: areAnimationsDisabled
            ? 1.0
            : achievement.isEarned
            ? 0.80
            : 0.95,
        end: 1.0,
      ),
      duration: areAnimationsDisabled ? Duration.zero : AppAnimationDuration.slow,
      curve: achievement.isEarned
          ? AppAnimationCurve.softBounce
          : AppAnimationCurve.smooth,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: SizedBox(
        width: size,
        height: size * 1.12,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(child: RepaintBoundary(child: _buildBadge())),
            _buildIcon(),
            if (!achievement.isEarned) _buildLock(context),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge() {
    return CustomPaint(
      painter: _AchievementBadgePainter(
        color: _badgeColor,
        isEarned: achievement.isEarned,
      ),
    );
  }

  Widget _buildIcon() {
    final Color badgeColor = _badgeColor;
    final IconData badgeIcon = _badgeIcon;
    final bool isEarned = achievement.isEarned;
    final double iconSize = size * 0.38;

    if (!isEarned) {
      return Icon(badgeIcon, color: badgeColor, size: iconSize);
    }

    return Builder(
      builder: (context) {
        final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

        return TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: areAnimationsDisabled ? 1.0 : 0.0, end: 1.0),
          duration: areAnimationsDisabled
              ? Duration.zero
              : AppAnimationDuration.achievement,
          curve: AppAnimationCurve.entrance,
          builder: (context, value, child) {
            return Icon(
              badgeIcon,
              color: badgeColor,
              size: iconSize,
              shadows: [
                Shadow(
                  color: badgeColor.withValues(alpha: 0.6 * value),
                  blurRadius: 12 * value,
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildLock(BuildContext context) {
    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Positioned(
      bottom: size * 0.10,
      right: size * 0.08,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: areAnimationsDisabled ? 1.0 : 0.0, end: 1.0),
        duration: areAnimationsDisabled
            ? Duration.zero
            : AppAnimationDuration.normal,
        curve: AppAnimationCurve.entrance,
        builder: (context, value, child) {
          return Opacity(opacity: value, child: child);
        },
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.lock_outline,
            size: size * 0.18,
            color: _badgeColor,
          ),
        ),
      ),
    );
  }

  Color get _badgeColor {
    if (!achievement.isEarned) {
      return const Color(0xFF656565);
    }

    switch (achievement.tier) {
      case AchievementTier.bronze:
        return const Color(0xFFCD7F32);

      case AchievementTier.silver:
        return const Color(0xFFBFCBD9);

      case AchievementTier.gold:
        return const Color(0xFFFFD700);

      case AchievementTier.platinum:
        return const Color(0xFF67E8F9);
    }
  }

  IconData get _badgeIcon {
    switch (achievement.type) {
      case AchievementType.workout:
        return Icons.fitness_center;

      case AchievementType.streak:
        return Icons.local_fire_department;

      case AchievementType.personalRecord:
        return Icons.emoji_events_outlined;

      case AchievementType.workoutDuration:
        return Icons.timer_outlined;

      case AchievementType.bodyMeasurement:
        return Icons.straighten;

      case AchievementType.personalGoal:
        return Icons.track_changes;
    }
  }
}

// Rozetin katmanlarını çizen CustomPainter

class _AchievementBadgePainter extends CustomPainter {
  const _AchievementBadgePainter({required this.color, required this.isEarned});

  final Color color;
  final bool isEarned;

  static final List<Offset> _hexagonVertices = List.generate(6, (index) {
    final double angle = (math.pi * 2 / 6) * index - math.pi / 2;

    return Offset(math.cos(angle), math.sin(angle));
  }, growable: false);

  @override
  void paint(Canvas canvas, Size size) {
    final Offset center = Offset(size.width / 2, size.height / 2);

    final double radius = size.width * 0.46;

    if (isEarned) {
      _drawGlow(canvas, center, radius);
    }

    _drawDepth(canvas, center, radius);
    _drawOuterLayer(canvas, center, radius);
    _drawInnerLayer(canvas, center, radius);
    _drawHighlight(canvas, center, radius);
  }

  // Rozetin dışındaki ışık efekti

  void _drawGlow(Canvas canvas, Offset center, double radius) {
    final Paint paint = Paint()
      ..color = color.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawPath(_buildHexagon(center, radius), paint);
  }

  // Rozetin üç boyutlu derinliği

  void _drawDepth(Canvas canvas, Offset center, double radius) {
    final Offset depthCenter = center.translate(0, radius * 0.10);

    final Paint paint = Paint()..color = Color.lerp(Colors.black, color, 0.25)!;

    canvas.drawPath(_buildHexagon(depthCenter, radius), paint);
  }

  // Metalik dış katman

  void _drawOuterLayer(Canvas canvas, Offset center, double radius) {
    final Path path = _buildHexagon(center, radius);

    final Paint paint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          color,
          Color.lerp(color, Colors.black, 0.65)!,
          color,
          Color.lerp(color, Colors.white, 0.35)!,
          Color.lerp(color, Colors.black, 0.50)!,
        ],
        stops: const [0.0, 0.25, 0.50, 0.75, 1.0],
      ).createShader(path.getBounds());

    canvas.drawPath(path, paint);

    final Paint borderPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.035
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, borderPaint);
  }

  // Rozetin iç katmanı

  void _drawInnerLayer(Canvas canvas, Offset center, double radius) {
    final Path path = _buildHexagon(center, radius * 0.80);

    final Paint paint = Paint()
      ..shader = RadialGradient(
        colors: [
          Color.lerp(Colors.black, color, 0.20)!,
          const Color(0xFF101010),
        ],
      ).createShader(path.getBounds());

    canvas.drawPath(path, paint);

    final Paint borderPaint = Paint()
      ..color = color.withValues(alpha: 0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.025;

    canvas.drawPath(path, borderPaint);
  }

  // Üst taraftaki metal parlaması

  void _drawHighlight(Canvas canvas, Offset center, double radius) {
    final Path highlightPath = Path()
      ..moveTo(center.dx - radius * 0.62, center.dy - radius * 0.36)
      ..lineTo(center.dx, center.dy - radius * 0.72)
      ..lineTo(center.dx + radius * 0.62, center.dy - radius * 0.36);

    final Paint paint = Paint()
      ..color = Colors.white.withValues(alpha: isEarned ? 0.35 : 0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = radius * 0.035
      ..strokeCap = StrokeCap.round;

    canvas.drawPath(highlightPath, paint);
  }

  // Altıgen şeklin oluşturulması

  Path _buildHexagon(Offset center, double radius) {
    final Path path = Path();

    for (int i = 0; i < _hexagonVertices.length; i++) {
      final Offset vertex = _hexagonVertices[i];

      final double x = center.dx + radius * vertex.dx;
      final double y = center.dy + radius * vertex.dy;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    return path..close();
  }

  @override
  bool shouldRepaint(covariant _AchievementBadgePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.isEarned != isEarned;
  }
}
