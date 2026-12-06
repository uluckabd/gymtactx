import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_page_transition.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';
import '../model/workout_history_filter.dart';
import '../model/workout_session.dart';
import '../widget/workout_history_card.dart';
import 'workout_summary_page.dart';

class WorkoutHistoryPage extends StatefulWidget {
  const WorkoutHistoryPage({super.key, required this.workouts});

  final List<WorkoutSession> workouts;

  @override
  State<WorkoutHistoryPage> createState() => _WorkoutHistoryPageState();
}

class _WorkoutHistoryPageState extends State<WorkoutHistoryPage> {
  final _strings = const AppStrings();

  final double _padding = 16;
  final double _spacing = 16;

  final ValueNotifier<WorkoutHistoryFilter> _filter = ValueNotifier(
    WorkoutHistoryFilter.all,
  );

  List<(WorkoutSession, DateTime?)> _workoutInput = const [];
  final _rowsByFilter =
      <
        WorkoutHistoryFilter,
        List<({WorkoutSession workout, bool showMonth})>
      >{};

  @override
  void initState() {
    super.initState();
    _updateWorkoutInput();
  }

  @override
  void didUpdateWidget(covariant WorkoutHistoryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    _updateWorkoutInput();
  }

  @override
  void dispose() {
    _filter.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_strings.workoutHistory)),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(_padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FadeSlideAnimation(
              child: _HistoryStatisticsCard(workouts: widget.workouts),
            ),
            SizedBox(height: _spacing),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval,
              child: _buildFilters(),
            ),
            SizedBox(height: _spacing),
            Expanded(child: _buildHistoryList()),
          ],
        ),
      ),
    );
  }

  Widget _buildFilters() {
    return ValueListenableBuilder<WorkoutHistoryFilter>(
      valueListenable: _filter,
      builder: (context, selectedFilter, child) {
        return Row(
          children: [
            Expanded(
              child: _buildFilterChip(
                title: _strings.filterAll,
                filter: WorkoutHistoryFilter.all,
                selectedFilter: selectedFilter,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildFilterChip(
                title: _strings.plannedWorkoutType,
                filter: WorkoutHistoryFilter.planned,
                selectedFilter: selectedFilter,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildFilterChip(
                title: _strings.freeWorkoutType,
                filter: WorkoutHistoryFilter.free,
                selectedFilter: selectedFilter,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterChip({
    required String title,
    required WorkoutHistoryFilter filter,
    required WorkoutHistoryFilter selectedFilter,
  }) {
    final isSelected = selectedFilter == filter;
    final theme = Theme.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppAnimationDuration.navigation;

    return ScaleTapAnimation(
      pressedScale: 0.96,
      child: ChoiceChip(
        label: Center(
          child: AnimatedDefaultTextStyle(
            duration: duration,
            curve: AppAnimationCurve.entrance,
            style: (theme.textTheme.labelLarge ?? const TextStyle()).copyWith(
              color: isSelected
                  ? theme.colorScheme.onPrimary
                  : theme.colorScheme.onSurface,
            ),
            child: Text(title),
          ),
        ),
        selected: isSelected,
        showCheckmark: false,
        selectedColor: theme.colorScheme.primary,
        shape: const StadiumBorder(),
        onSelected: (_) {
          _filter.value = filter;
        },
      ),
    );
  }

  Widget _buildHistoryList() {
    return ValueListenableBuilder<WorkoutHistoryFilter>(
      valueListenable: _filter,
      builder: (context, filter, child) {
        final rows = _rowsByFilter.putIfAbsent(
          filter,
          () => _prepareRows(filter),
        );

        if (rows.isEmpty) {
          return FadeSlideAnimation(
            key: ValueKey(filter),
            child: _buildEmptyState(),
          );
        }

        return ListView.builder(
          key: ValueKey(filter),
          itemCount: rows.length,
          itemBuilder: (context, index) {
            final (:workout, :showMonth) = rows[index];

            final delayIndex = index > 4 ? 4 : index;

            return FadeSlideAnimation(
              key: ObjectKey(workout),
              delay: AppAnimationDuration.staggerInterval * delayIndex,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (showMonth) _buildMonthHeader(workout),
                  ScaleTapAnimation(
                    pressedScale: 0.97,
                    child: WorkoutHistoryCard(
                      session: workout,
                      onTap: () => _handleWorkoutDetail(workout),
                    ),
                  ),
                  SizedBox(height: _spacing),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildMonthHeader(WorkoutSession workout) {
    final date = workout.finishedAt;

    if (date == null) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Text(
        _strings.monthAndYear(date),
        style: Theme.of(context).textTheme.titleSmall,
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history, size: 64, color: theme.colorScheme.primary),
          const SizedBox(height: 20),
          Text(
            widget.workouts.isEmpty
                ? _strings.noWorkoutHistory
                : _strings.noFilteredWorkouts,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          if (widget.workouts.isEmpty) ...[
            const SizedBox(height: 12),
            Text(
              _strings.noWorkoutHistoryDescription,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ],
      ),
    );
  }

  void _updateWorkoutInput() {
    final input = [
      for (final workout in widget.workouts) (workout, workout.finishedAt),
    ];
    if (listEquals(_workoutInput, input)) return;
    _workoutInput = input;
    _rowsByFilter.clear();
  }

  List<({WorkoutSession workout, bool showMonth})> _prepareRows(
    WorkoutHistoryFilter filter,
  ) {
    final workouts = _workoutInput.map((entry) => entry.$1).where((workout) {
      switch (filter) {
        case WorkoutHistoryFilter.all:
          return true;

        case WorkoutHistoryFilter.planned:
          return !workout.isFreeWorkout;

        case WorkoutHistoryFilter.free:
          return workout.isFreeWorkout;
      }
    }).toList();

    workouts.sort((first, second) {
      final firstDate = first.finishedAt ?? DateTime(1970);

      final secondDate = second.finishedAt ?? DateTime(1970);

      return secondDate.compareTo(firstDate);
    });

    final rows = <({WorkoutSession workout, bool showMonth})>[];
    DateTime? previous;
    for (final workout in workouts) {
      final current = workout.finishedAt;
      rows.add((
        workout: workout,
        showMonth:
            rows.isEmpty ||
            current?.month != previous?.month ||
            current?.year != previous?.year,
      ));
      previous = current;
    }
    return rows;
  }

  void _handleWorkoutDetail(WorkoutSession workout) {
    Navigator.of(context).push(
      AppPageTransition<void>(
        page: WorkoutSummaryPage(session: workout, isHistoryView: true),
      ),
    );
  }
}

// Geçmiş istatistikleri

class _HistoryStatisticsCard extends StatelessWidget {
  const _HistoryStatisticsCard({required this.workouts});

  final List<WorkoutSession> workouts;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _strings.workoutHistoryTitle,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _HistoryStatistic(
                  icon: Icons.fitness_center,
                  value: workouts.length.toDouble(),
                  valueFormatter: (value) => value.round().toString(),
                  title: _strings.totalWorkouts,
                ),
              ),
              Expanded(
                child: _HistoryStatistic(
                  icon: Icons.timer_outlined,
                  value: _totalMinutes.toDouble(),
                  valueFormatter: _formatDuration,
                  title: _strings.totalWorkoutDuration,
                ),
              ),
              Expanded(
                child: _HistoryStatistic(
                  icon: Icons.monitor_weight_outlined,
                  value: _totalVolume,
                  valueFormatter: (value) => value.toStringAsFixed(0),
                  title:
                      '${_strings.workoutVolume} '
                      '(${_strings.kilogram})',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  double get _totalVolume {
    return workouts.fold(0.0, (total, workout) => total + workout.totalVolume);
  }

  int get _totalMinutes => workouts.fold<int>(
    0,
    (total, workout) => total + workout.elapsedDuration.inMinutes,
  );

  String _formatDuration(double value) {
    final minutes = value.round();

    if (minutes < 60) {
      return _strings.minutesLabel(minutes);
    }

    return _strings.hoursLabel(minutes / 60, decimalPlaces: 1);
  }
}

class _HistoryStatistic extends StatelessWidget {
  const _HistoryStatistic({
    required this.icon,
    required this.value,
    required this.valueFormatter,
    required this.title,
  });

  final IconData icon;
  final double value;
  final String Function(double) valueFormatter;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 24),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: MediaQuery.disableAnimationsOf(context) ? value : 0,
            end: value,
          ),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.progress,
          curve: AppAnimationCurve.entrance,
          builder: (context, animatedValue, child) {
            return FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                valueFormatter(animatedValue),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
