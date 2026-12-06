import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../model/workout_session.dart';

class OngoingWorkoutCard extends StatelessWidget {
  const OngoingWorkoutCard({
    super.key,
    required this.session,
    required this.onResumePressed,
  });

  final WorkoutSession session;
  final VoidCallback onResumePressed;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: colorScheme.primary.withValues(alpha: 0.08),
        border: Border.all(color: colorScheme.primary),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context),
          const SizedBox(height: 16),
          _buildProgress(context),
          const SizedBox(height: 16),
          _buildResumeButton(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(Icons.timer_outlined, color: theme.colorScheme.primary, size: 36),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _strings.ongoingWorkout,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _strings.workoutSubtitle(
                  session.title,
                  session.elapsedDuration.inMinutes,
                ),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgress(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _strings.completedSetProgress(
                session.completedSetCount,
                session.totalSetCount,
              ),
              style: theme.textTheme.bodySmall,
            ),
            Text(
              _strings.formatPercentage(session.progressPercentage),
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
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
      ],
    );
  }

  Widget _buildResumeButton() {
    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        onPressed: onResumePressed,
        icon: const Icon(Icons.play_arrow),
        label: Text(_strings.resumeWorkout),
      ),
    );
  }
}
