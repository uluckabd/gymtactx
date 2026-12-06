import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';
import '../model/workout_exercise.dart';
import '../model/workout_session.dart';
import '../model/workout_set.dart';

class WorkoutSummaryPage extends StatelessWidget {
  const WorkoutSummaryPage({
    super.key,
    required this.session,
    this.isHistoryView = false,
  });

  final WorkoutSession session;
  final bool isHistoryView;

  final _strings = const AppStrings();

  final double _padding = 16;
  final double _spacing = 20;
  final double _itemSpacing = 12;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: isHistoryView,
      child: Scaffold(
        appBar: _buildAppBar(),
        body: _buildBody(context),
        bottomNavigationBar: isHistoryView ? null : _buildSaveButton(context),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: isHistoryView,
      title: Text(_strings.workoutSummary),
    );
  }

  Widget _buildBody(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(_padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildEntrance(_buildSuccessHeader(context), 0),
            SizedBox(height: _spacing),
            _buildEntrance(_buildStatistics(), 1),
            SizedBox(height: _spacing),
            _buildEntrance(_buildDetailsTitle(context), 2),
            SizedBox(height: _itemSpacing),
            _buildExerciseDetails(),
            if (session.note.trim().isNotEmpty) ...[
              SizedBox(height: _spacing),
              _buildEntrance(_buildWorkoutNote(context), 4),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEntrance(Widget child, int index) {
    if (isHistoryView) return child;
    return FadeSlideAnimation(
      delay: AppAnimationDuration.staggerInterval * math.min(index, 3),
      child: child,
    );
  }

  // Başarı başlığı

  Widget _buildSuccessHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        _buildSuccessVisual(context),
        const SizedBox(height: 16),
        Text(
          _strings.workoutFinished,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(session.title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(
          _strings.workoutCompletedMessage,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildSuccessVisual(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    final icon = Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.10),
        border: Border.all(color: color),
      ),
      child: Icon(Icons.check, size: 48, color: color),
    );

    if (isHistoryView || MediaQuery.disableAnimationsOf(context)) {
      return icon;
    }

    return SizedBox(
      height: 116,
      width: 220,
      child: Stack(
        alignment: Alignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.65, end: 1),
            duration: AppAnimationDuration.achievement,
            curve: AppAnimationCurve.softBounce,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: icon,
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: AppAnimationDuration.progress,
                curve: AppAnimationCurve.linear,
                builder: (context, progress, child) => CustomPaint(
                  painter: _WorkoutCelebrationPainter(
                    progress: progress,
                    color: color,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Antrenman istatistikleri

  Widget _buildStatistics() {
    final cards = <Widget>[
      _SummaryStatisticCard(
        icon: Icons.timer_outlined,
        value: _formattedDuration,
        title: _strings.workoutDuration,
        numericValue: session.elapsedDuration.inSeconds.toDouble(),
        valueFormatter: (value) =>
            _formatDuration(Duration(seconds: value.round())),
        animate: !isHistoryView,
      ),
      _SummaryStatisticCard(
        icon: Icons.layers_outlined,
        value: '${session.completedSetCount}/${session.totalSetCount}',
        title: _strings.completedSets,
        numericValue: session.completedSetCount.toDouble(),
        valueFormatter: (value) => '${value.round()}/${session.totalSetCount}',
        animate: !isHistoryView,
      ),
      _SummaryStatisticCard(
        icon: Icons.monitor_weight_outlined,
        value: '${_formatNumber(session.totalVolume)} ${_strings.kilogram}',
        title: _strings.totalVolume,
        numericValue: session.totalVolume,
        valueFormatter: (value) =>
            '${_formatNumber(value)} ${_strings.kilogram}',
        animate: !isHistoryView,
      ),
      _SummaryStatisticCard(
        icon: Icons.fitness_center,
        value: '${session.performedExerciseCount}/${session.exerciseCount}',
        title: _strings.performedExercises,
        numericValue: session.performedExerciseCount.toDouble(),
        valueFormatter: (value) => '${value.round()}/${session.exerciseCount}',
        animate: !isHistoryView,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: _itemSpacing,
        mainAxisSpacing: _itemSpacing,
        mainAxisExtent: 132,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) => _buildEntrance(cards[index], index),
    );
  }

  // Hareket detayları

  Widget _buildDetailsTitle(BuildContext context) {
    return Text(
      _strings.workoutDetails,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildExerciseDetails() {
    return ListView.separated(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: session.exercises.length,
      separatorBuilder: (context, index) {
        return SizedBox(height: _itemSpacing);
      },
      itemBuilder: (context, index) {
        final exercise = session.exercises[index];
        return KeyedSubtree(
          key: ObjectKey(exercise),
          child: _buildEntrance(
            _SummaryExerciseCard(exercise: exercise),
            3 + math.min(index, 4),
          ),
        );
      },
    );
  }

  // Antrenman notu

  Widget _buildWorkoutNote(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: theme.colorScheme.onSurface.withValues(alpha: 0.055),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _strings.workoutNote,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 10),
          Text(session.note, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }

  // Kaydetme butonu

  Widget _buildSaveButton(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(_padding),
        child: ScaleTapAnimation(
          pressedScale: 0.96,
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: () => _handleSave(context),
              child: Text(_strings.saveWorkout),
            ),
          ),
        ),
      ),
    );
  }

  void _handleSave(BuildContext context) {
    Navigator.of(context).pop(true);
  }

  String get _formattedDuration => _formatDuration(session.elapsedDuration);

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    final seconds = duration.inSeconds % 60;

    if (hours > 0) {
      return '$hours:${minutes.toString().padLeft(2, '0')}:'
          '${seconds.toString().padLeft(2, '0')}';
    }

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  String _formatNumber(double value) {
    return value == value.truncateToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
  }
}

// İstatistik kartı

class _SummaryStatisticCard extends StatelessWidget {
  const _SummaryStatisticCard({
    required this.icon,
    required this.value,
    required this.title,
    required this.numericValue,
    required this.valueFormatter,
    required this.animate,
  });

  final double numericValue;
  final String Function(double) valueFormatter;
  final bool animate;
  final IconData icon;
  final String value;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 132,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.055),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 26, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: !animate || MediaQuery.disableAnimationsOf(context)
                ? Text(value, style: theme.textTheme.headlineSmall)
                : TweenAnimationBuilder<double>(
                    tween: Tween<double>(begin: 0, end: numericValue),
                    duration: AppAnimationDuration.progress,
                    curve: AppAnimationCurve.entrance,
                    builder: (context, animatedValue, child) => Text(
                      valueFormatter(animatedValue),
                      style: theme.textTheme.headlineSmall,
                    ),
                  ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

// Hareket sonuç kartı

class _SummaryExerciseCard extends StatelessWidget {
  const _SummaryExerciseCard({required this.exercise});

  final WorkoutExercise exercise;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: theme.colorScheme.onSurface.withValues(alpha: 0.055),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: Icon(
          exercise.isCompleted
              ? Icons.check_circle_outline
              : Icons.fitness_center,
          color: theme.colorScheme.primary,
        ),
        title: Text(exercise.exercise.name, style: theme.textTheme.titleSmall),
        subtitle: Text(
          '${exercise.completedSetCount}/'
          '${exercise.setCount} ${_strings.set}',
          style: theme.textTheme.bodySmall,
        ),
        children: [_buildSetDetails(context)],
      ),
    );
  }

  Widget _buildSetDetails(BuildContext context) {
    final completedSets = exercise.sets.asMap().entries.where(
      (entry) => entry.value.isCompleted,
    );

    if (completedSets.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          _strings.noCompletedSets,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          const Divider(),
          ...completedSets.map(
            (entry) => _buildSetRow(context, entry.key, entry.value),
          ),
        ],
      ),
    );
  }

  Widget _buildSetRow(BuildContext context, int index, WorkoutSet set) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            '${_strings.set} ${index + 1}',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _formatSet(set),
              textAlign: TextAlign.end,
              style: theme.textTheme.titleSmall,
            ),
          ),
          const SizedBox(width: 12),
          Icon(Icons.check, size: 18, color: theme.colorScheme.primary),
        ],
      ),
    );
  }

  String _formatSet(WorkoutSet set) {
    if (exercise.recommendedDistanceKm > 0) {
      return '${_formatNumber(set.distanceKm)} '
          '${_strings.kilometer} · '
          '${set.durationSeconds} ${_strings.second}';
    }

    if (exercise.recommendedDurationSeconds > 0) {
      return '${_formatNumber(set.weight)} '
          '${_strings.kilogram} · '
          '${set.durationSeconds} ${_strings.second}';
    }

    return '${_formatNumber(set.weight)} '
        '${_strings.kilogram} × ${set.repetitions}';
  }

  String _formatNumber(double value) {
    return value == value.truncateToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
  }
}

// Tek seferlik antrenman tamamlama kutlaması.
class _WorkoutCelebrationPainter extends CustomPainter {
  _WorkoutCelebrationPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  static const int _particleCount = 22;

  static final Paint _paint = Paint();

  static final RRect _particleShape = RRect.fromRectAndRadius(
    const Rect.fromLTWH(-2, -4, 4, 8),
    const Radius.circular(1),
  );

  static final _particles = _createParticles();

  static List<({double angle, double dx, double dy})> _createParticles() {
    final random = math.Random(42);

    return List.generate(_particleCount, (index) {
      final angle = random.nextDouble() * 2 * math.pi;
      final distance = 42 + random.nextDouble() * 46;

      return (
        angle: angle,
        dx: math.cos(angle) * distance,
        dy: math.sin(angle) * distance * 0.65,
      );
    }, growable: false);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;

    final center = Offset(size.width / 2, size.height / 2);

    final remaining = 1 - progress;
    final travel = 1 - remaining * remaining;
    final gravity = 12 * progress * progress;

    final primaryColor = color.withValues(alpha: remaining);
    final whiteColor = Colors.white.withValues(alpha: remaining);

    canvas.save();
    canvas.clipRect(Offset.zero & size);

    for (var i = 0; i < _particleCount; i++) {
      final particle = _particles[i];

      final position =
          center + Offset(particle.dx * travel, particle.dy * travel + gravity);

      _paint.color = i % 3 == 0 ? whiteColor : primaryColor;

      canvas.save();
      canvas.translate(position.dx, position.dy);
      canvas.rotate(particle.angle + progress * 4);
      canvas.drawRRect(_particleShape, _paint);
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _WorkoutCelebrationPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
