import 'dart:math' as math;

import 'package:flutter/material.dart';

class AnimatedSplashLogo extends StatelessWidget {
  const AnimatedSplashLogo({super.key, required this.animation});

  final Animation<double> animation;

  final double _logoSize = 150;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final double progress = animation.value;

        return Transform.scale(
          scale: 0.65 + (progress * 0.35),
          child: Opacity(
            opacity: progress,
            child: SizedBox(
              width: _logoSize,
              height: _logoSize,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  _buildGlow(colorScheme, progress),
                  _buildOuterRing(colorScheme),
                  _buildAnimatedRing(colorScheme, progress),
                  _buildLogo(colorScheme),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Neon ışık efekti

  Widget _buildGlow(ColorScheme colorScheme, double progress) {
    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.20 * progress),
            blurRadius: 50,
            spreadRadius: 15,
          ),
        ],
      ),
    );
  }

  // Sabit dış halka

  Widget _buildOuterRing(ColorScheme colorScheme) {
    return Container(
      width: 146,
      height: 146,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colorScheme.primary.withValues(alpha: 0.12)),
      ),
    );
  }

  // Animasyonlu iç halka

  Widget _buildAnimatedRing(ColorScheme colorScheme, double progress) {
    return Transform.rotate(
      angle: progress * math.pi * 2,
      child: CustomPaint(
        size: const Size(124, 124),
        painter: _SplashRingPainter(color: colorScheme.primary),
      ),
    );
  }

  // Şimşek logosu

  Widget _buildLogo(ColorScheme colorScheme) {
    return Icon(
      Icons.bolt_rounded,
      size: 96,
      color: colorScheme.primary,
      shadows: [
        Shadow(
          color: colorScheme.primary.withValues(alpha: 0.30),
          blurRadius: 20,
        ),
      ],
    );
  }
}

class _SplashRingPainter extends CustomPainter {
  const _SplashRingPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Rect rect = Offset.zero & size;

    final Paint backgroundPaint = Paint()
      ..color = color.withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final Paint ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    canvas.drawOval(rect, backgroundPaint);

    canvas.drawArc(rect, -math.pi / 2, math.pi * 0.85, false, ringPaint);

    canvas.drawArc(rect, math.pi / 2, math.pi * 0.35, false, ringPaint);
  }

  @override
  bool shouldRepaint(covariant _SplashRingPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
