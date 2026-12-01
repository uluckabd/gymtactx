import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../model/workout_session.dart';

class WorkoutHistoryCard extends StatelessWidget {
  const WorkoutHistoryCard({
    super.key,
    required this.session,
    required this.onTap,
  });

  final WorkoutSession session;
  final VoidCallback onTap;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: theme.colorScheme.onSurface.withValues(alpha: 0.055),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.25),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),
              _buildStatistics(),
              const SizedBox(height: 16),
              _buildFooter(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(Icons.fitness_center, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                session.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(_formattedDate, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        Icon(Icons.chevron_right, color: theme.colorScheme.onSurfaceVariant),
      ],
    );
  }

  Widget _buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: _HistoryCardValue(
            icon: Icons.timer_outlined,
            value:
                '${session.elapsedDuration.inMinutes} '
                '${_strings.minute}',
          ),
        ),
        Expanded(
          child: _HistoryCardValue(
            icon: Icons.layers_outlined,
            value:
                '${session.completedSetCount} '
                '${_strings.set}',
          ),
        ),
        Expanded(
          child: _HistoryCardValue(
            icon: Icons.monitor_weight_outlined,
            value:
                '${session.totalVolume.toStringAsFixed(0)} '
                '${_strings.kilogram}',
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            session.isFreeWorkout
                ? _strings.freeWorkout
                : _strings.plannedWorkoutType,
            style: theme.textTheme.bodySmall,
          ),
        ),
        Icon(
          Icons.check_circle_outline,
          size: 16,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 6),
        Text(
          _strings.completedWorkout,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  String get _formattedDate {
    final date = session.finishedAt;

    if (date == null) {
      return _strings.noPreviousRecord;
    }

    return '${date.day} '
        '${_strings.monthNames[date.month - 1]} '
        '${date.year}';
  }
}

class _HistoryCardValue extends StatelessWidget {
  const _HistoryCardValue({required this.icon, required this.value});

  final IconData icon;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.primary),
        const SizedBox(width: 4),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value, style: theme.textTheme.bodySmall),
          ),
        ),
      ],
    );
  }
}
