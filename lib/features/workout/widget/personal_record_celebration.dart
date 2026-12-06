import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../model/workout_personal_record.dart';

class PersonalRecordCelebration extends StatefulWidget {
  const PersonalRecordCelebration({super.key, required this.record});

  final WorkoutPersonalRecord record;

  @override
  State<PersonalRecordCelebration> createState() =>
      _PersonalRecordCelebrationState();
}

class _PersonalRecordCelebrationState extends State<PersonalRecordCelebration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;

  WorkoutPersonalRecord get _record => widget.record;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: AppAnimationDuration.progress,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (MediaQuery.disableAnimationsOf(context)) {
      _animationController.value = 1;
    } else if (_animationController.isDismissed) {
      _animationController.forward();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Dialog(
      backgroundColor: colorScheme.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTrophy(),
                  const SizedBox(height: 20),
                  _buildTitle(),
                  const SizedBox(height: 24),
                  _buildWeightComparison(),
                  const SizedBox(height: 20),
                  _buildImprovement(),
                  const SizedBox(height: 24),
                  _buildContinueButton(),
                ],
              ),
            ),
            if (!animationsDisabled)
              Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _RecordConfettiPainter(
                        animation: _animationController,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // Kupa animasyonu

  Widget _buildTrophy() {
    final colorScheme = Theme.of(context).colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.5,
        end: 1.0,
      ),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.achievement,
      curve: AppAnimationCurve.softBounce,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        width: 90,
        height: 90,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colorScheme.primary.withValues(alpha: 0.10),
          border: Border.all(
            color: colorScheme.primary.withValues(alpha: 0.60),
          ),
          boxShadow: [
            BoxShadow(
              color: colorScheme.primary.withValues(alpha: 0.18),
              blurRadius: 25,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Icon(
          Icons.emoji_events_outlined,
          size: 52,
          color: colorScheme.primary,
        ),
      ),
    );
  }

  // Rekor başlığı

  Widget _buildTitle() {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          'YENİ REKOR!',
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Bir kez daha sınırlarını aştın.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        Text(
          _record.exerciseName,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge,
        ),
      ],
    );
  }

  // Önceki ve yeni rekor

  Widget _buildWeightComparison() {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: _buildWeightValue(
            title: 'Önceki rekor',
            weight: _record.previousWeight,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Icon(Icons.arrow_forward, color: theme.colorScheme.onSurfaceVariant),
        Expanded(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: MediaQuery.disableAnimationsOf(context)
                  ? _record.currentWeight
                  : _record.previousWeight,
              end: _record.currentWeight,
            ),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppAnimationDuration.progress,
            curve: AppAnimationCurve.entrance,
            builder: (context, value, child) {
              return _buildWeightValue(
                title: 'Yeni rekor',
                weight: value,
                color: theme.colorScheme.primary,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildWeightValue({
    required String title,
    required double weight,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${_formatNumber(weight)} kg',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  // Gelişim etiketi

  Widget _buildImprovement() {
    final theme = Theme.of(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.75,
        end: 1.0,
      ),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.achievement,
      curve: AppAnimationCurve.softBounce,
      builder: (context, value, child) {
        return Transform.scale(scale: value, child: child);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          '+${_formatNumber(_record.improvement)} kg · '
          '%${_formatNumber(_record.improvementPercentage)} gelişim',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildContinueButton() {
    return ScaleTapAnimation(
      pressedScale: 0.96,
      child: SizedBox(
        width: double.infinity,
        height: 48,
        child: ElevatedButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Antrenmana devam et'),
        ),
      ),
    );
  }

  String _formatNumber(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1).replaceAll('.', ',');
  }
}

// Mini konfeti animasyonu

class _RecordConfettiPainter extends CustomPainter {
  _RecordConfettiPainter({required this.animation, required this.color})
    : super(repaint: animation);

  final Animation<double> animation;
  final Color color;

  static const int _particleCount = 32;

  static final List<Offset> _particleOffsets = List<Offset>.generate(
    _particleCount,
    (index) {
      final angle = index / _particleCount * 2 * math.pi;
      final distance = 70.0 + (index % 5) * 22;

      return Offset(math.cos(angle) * distance, math.sin(angle) * distance);
    },
    growable: false,
  );

  static final RRect _particleShape = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-2.5, -5, 5, 10),
    const Radius.circular(1.5),
  );

  final Paint _paint = Paint();

  @override
  void paint(Canvas canvas, Size size) {
    final progress = animation.value;

    if (progress >= 1 || progress <= 0) return;

    final origin = Offset(size.width / 2, 70);
    final alpha = (1 - progress).clamp(0.0, 1.0).toDouble();
    final primaryColor = color.withValues(alpha: alpha);
    final whiteColor = Colors.white.withValues(alpha: alpha);
    final gravity = 150 * progress * progress;
    final rotation = progress * math.pi * 2;

    for (int index = 0; index < _particleCount; index++) {
      final offset = _particleOffsets[index];
      final x = origin.dx + offset.dx * progress;
      final y = origin.dy + offset.dy * progress + gravity;

      // Önceki çizimde tüm renklerin alfa değeri aynı şekilde eziliyordu.
      _paint.color = index % 3 == 1 ? whiteColor : primaryColor;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(index + rotation);
      canvas.drawRRect(_particleShape, _paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _RecordConfettiPainter oldDelegate) {
    return oldDelegate.animation != animation || oldDelegate.color != color;
  }
}
