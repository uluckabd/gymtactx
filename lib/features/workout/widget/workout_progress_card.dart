import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../controller/workout_controller.dart';

class WorkoutProgressCard extends StatelessWidget {
  const WorkoutProgressCard({super.key, required this.controller});

  final WorkoutController controller;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          decoration: _buildDecoration(context),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTitle(context),
              const SizedBox(height: 16),
              _buildStatistics(),
              const SizedBox(height: 16),
              _buildProgress(context),
            ],
          ),
        );
      },
    );
  }

  BoxDecoration _buildDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      color: colorScheme.onSurface.withValues(alpha: 0.055),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: colorScheme.outline.withValues(alpha: 0.25)),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      controller.session.title,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildStatistics() {
    final session = controller.session;

    return Row(
      children: [
        Expanded(
          child: _ProgressStatistic(
            icon: Icons.timer_outlined,
            value: _formattedDuration,
            title: _strings.duration,
          ),
        ),
        Expanded(
          child: _ProgressStatistic(
            icon: Icons.layers_outlined,
            value:
                '${session.completedSetCount}/'
                '${session.totalSetCount}',
            title: _strings.set,
          ),
        ),
        Expanded(
          child: _ProgressStatistic(
            icon: Icons.monitor_weight_outlined,
            value:
                '${_formatVolume(session.totalVolume)} '
                '${_strings.kilogram}',
            title: _strings.workoutVolume,
          ),
        ),
      ],
    );
  }

  Widget _buildProgress(BuildContext context) {
    final theme = Theme.of(context);
    final session = controller.session;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: session.progress,
            minHeight: 6,
            backgroundColor: theme.colorScheme.onSurface.withValues(
              alpha: 0.10,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          '${_strings.workoutProgress} · '
          '%${session.progressPercentage}',
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  String get _formattedDuration {
    final duration = controller.elapsedDuration;

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    final minuteText = minutes.toString().padLeft(2, '0');

    final secondText = seconds.toString().padLeft(2, '0');

    if (hours > 0) {
      return '$hours:$minuteText:$secondText';
    }

    return '$minuteText:$secondText';
  }

  String _formatVolume(double value) {
    if (value == value.truncateToDouble()) {
      return value.toStringAsFixed(0);
    }

    return value.toStringAsFixed(1);
  }
}

class _ProgressStatistic extends StatelessWidget {
  const _ProgressStatistic({
    required this.icon,
    required this.value,
    required this.title,
  });

  final IconData icon;
  final String value;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(icon, size: 24, color: theme.colorScheme.primary),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
