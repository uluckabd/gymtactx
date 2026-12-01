import 'package:flutter/material.dart';

import '../../product/language/app_strings.dart';
import 'model/workout_exercise.dart';
import 'model/workout_session.dart';
import 'model/workout_set.dart';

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
            _buildSuccessHeader(context),
            SizedBox(height: _spacing),
            _buildStatistics(),
            SizedBox(height: _spacing),
            _buildDetailsTitle(context),
            SizedBox(height: _itemSpacing),
            _buildExerciseDetails(),
            if (session.note.trim().isNotEmpty) ...[
              SizedBox(height: _spacing),
              _buildWorkoutNote(context),
            ],
          ],
        ),
      ),
    );
  }

  // Başarı başlığı

  Widget _buildSuccessHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Container(
          width: 84,
          height: 84,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colorScheme.primary.withValues(alpha: 0.10),
            border: Border.all(color: theme.colorScheme.primary),
          ),
          child: Icon(Icons.check, size: 48, color: theme.colorScheme.primary),
        ),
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

  // Antrenman istatistikleri

  Widget _buildStatistics() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryStatisticCard(
                icon: Icons.timer_outlined,
                value: _formattedDuration,
                title: _strings.workoutDuration,
              ),
            ),
            SizedBox(width: _itemSpacing),
            Expanded(
              child: _SummaryStatisticCard(
                icon: Icons.layers_outlined,
                value:
                    '${session.completedSetCount}/'
                    '${session.totalSetCount}',
                title: _strings.completedSets,
              ),
            ),
          ],
        ),
        SizedBox(height: _itemSpacing),
        Row(
          children: [
            Expanded(
              child: _SummaryStatisticCard(
                icon: Icons.monitor_weight_outlined,
                value:
                    '${_formatNumber(session.totalVolume)} '
                    '${_strings.kilogram}',
                title: _strings.totalVolume,
              ),
            ),
            SizedBox(width: _itemSpacing),
            Expanded(
              child: _SummaryStatisticCard(
                icon: Icons.fitness_center,
                value:
                    '${session.performedExerciseCount}/'
                    '${session.exerciseCount}',
                title: _strings.performedExercises,
              ),
            ),
          ],
        ),
      ],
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
        return _SummaryExerciseCard(exercise: session.exercises[index]);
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
        child: SizedBox(
          height: 48,
          child: ElevatedButton(
            onPressed: () => _handleSave(context),
            child: Text(_strings.saveWorkout),
          ),
        ),
      ),
    );
  }

  void _handleSave(BuildContext context) {
    Navigator.of(context).pop(true);
  }

  String get _formattedDuration {
    final duration = session.elapsedDuration;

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
  });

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
            child: Text(value, style: theme.textTheme.headlineSmall),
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
