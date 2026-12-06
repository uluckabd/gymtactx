import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import '../model/scheduled_workout.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  final _strings = const AppStrings();

  final double _horizontalPadding = 16;
  final double _verticalPadding = 16;
  final double _sectionSpacing = 16;

  late final ValueNotifier<DateTime> _selectedDate;
  late final Map<DateTime, ScheduledWorkout> _workoutsByDate;

  DateTime get _visibleMonth {
    final date = _selectedDate.value;
    return DateTime(date.year, date.month);
  }

  @override
  void initState() {
    super.initState();

    final DateTime today = DateUtils.dateOnly(DateTime.now());

    _selectedDate = ValueNotifier<DateTime>(today);
    final workoutsByDate = <DateTime, ScheduledWorkout>{};
    for (final workout in _createSampleWorkouts()) {
      // Aynı gün için önceki ilk eşleşme davranışını koru.
      workoutsByDate.putIfAbsent(DateUtils.dateOnly(workout.date), () => workout);
    }
    _workoutsByDate = Map.unmodifiable(workoutsByDate);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildBody());
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Text(_strings.myCalendar),
      actions: [
        ScaleTapAnimation(
          pressedScale: 0.90,
          child: IconButton(
            onPressed: _handleToday,
            tooltip: _strings.today,
            icon: const Icon(Icons.today_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: _horizontalPadding,
          vertical: _verticalPadding,
        ),
        child: Column(
          children: [
            FadeSlideAnimation(child: _buildCalendar()),
            SizedBox(height: _sectionSpacing),
            Expanded(child: _buildDailyProgram()),
          ],
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    return ValueListenableBuilder<DateTime>(
      valueListenable: _selectedDate,
      builder: (context, selectedDate, child) {
        return _CalendarCard(
          visibleMonth: DateTime(selectedDate.year, selectedDate.month),
          selectedDate: selectedDate,
          workoutsByDate: _workoutsByDate,
          onDateSelected: _handleDateSelected,
          onPreviousMonth: _handlePreviousMonth,
          onNextMonth: _handleNextMonth,
        );
      },
    );
  }

  Widget _buildDailyProgram() {
    return ValueListenableBuilder<DateTime>(
      valueListenable: _selectedDate,
      builder: (context, selectedDate, child) {
        return AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.normal,
          switchInCurve: AppAnimationCurve.entrance,
          layoutBuilder: (currentChild, previousChildren) {
            return Stack(
              fit: StackFit.expand,
              children: [
                for (final child in previousChildren)
                  IgnorePointer(child: ExcludeSemantics(child: child)),
                if (currentChild != null) currentChild,
              ],
            );
          },
          child: _DailyProgramView(
            key: ValueKey(selectedDate),
            date: selectedDate,
            workout: _findWorkout(selectedDate),
          ),
        );
      },
    );
  }

  // Tarih seçimi

  void _handleDateSelected(DateTime date) {
    _selectedDate.value = DateUtils.dateOnly(date);
  }

  void _handlePreviousMonth() {
    _changeMonth(-1);
  }

  void _handleNextMonth() {
    _changeMonth(1);
  }

  void _changeMonth(int direction) {
    final DateTime newMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + direction,
    );

    _selectedDate.value = newMonth;
  }

  void _handleToday() {
    final DateTime today = DateUtils.dateOnly(DateTime.now());

    _selectedDate.value = today;
  }

  // Seçilen güne ait antrenmanı bulma

  ScheduledWorkout? _findWorkout(DateTime date) {
    return _workoutsByDate[DateUtils.dateOnly(date)];
  }

  // Geçici antrenman verileri

  List<ScheduledWorkout> _createSampleWorkouts() {
    final DateTime today = DateUtils.dateOnly(DateTime.now());

    return [
      ScheduledWorkout(
        date: DateTime(today.year, today.month, today.day - 6),
        title: 'Göğüs & Triceps',
        category: ExerciseCategory.strength,
        estimatedMinutes: 60,
        status: WorkoutStatus.completed,
        exercises: const [
          Exercise(
            name: 'Bench Press',
            category: ExerciseCategory.strength,
            muscleGroup: MuscleGroup.chest,
            setCount: 4,
            repetitionCount: 12,
          ),
          Exercise(
            name: 'Cable Fly',
            category: ExerciseCategory.strength,
            muscleGroup: MuscleGroup.chest,
            setCount: 3,
            repetitionCount: 15,
          ),
          Exercise(
            name: 'Triceps Pushdown',
            category: ExerciseCategory.strength,
            muscleGroup: MuscleGroup.triceps,
            setCount: 3,
            repetitionCount: 12,
          ),
        ],
      ),
      ScheduledWorkout(
        date: DateTime(today.year, today.month, today.day - 4),
        title: 'Kardiyo',
        category: ExerciseCategory.cardio,
        estimatedMinutes: 35,
        status: WorkoutStatus.missed,
        exercises: const [
          Exercise(
            name: 'Treadmill',
            category: ExerciseCategory.cardio,
            duration: 20,
            durationUnit: ExerciseDurationUnit.minute,
          ),
          Exercise(
            name: 'Cycling',
            category: ExerciseCategory.cardio,
            duration: 15,
            durationUnit: ExerciseDurationUnit.minute,
          ),
        ],
      ),
      ScheduledWorkout(
        date: DateTime(today.year, today.month, today.day - 2),
        title: 'Bacak',
        category: ExerciseCategory.strength,
        estimatedMinutes: 50,
        status: WorkoutStatus.completed,
        exercises: const [
          Exercise(
            name: 'Squat',
            category: ExerciseCategory.strength,
            muscleGroup: MuscleGroup.leg,
            setCount: 4,
            repetitionCount: 10,
          ),
          Exercise(
            name: 'Leg Press',
            category: ExerciseCategory.strength,
            muscleGroup: MuscleGroup.leg,
            setCount: 3,
            repetitionCount: 12,
          ),
        ],
      ),
      ScheduledWorkout(
        date: today,
        title: 'Sırt & Biceps',
        category: ExerciseCategory.strength,
        estimatedMinutes: 60,
        status: WorkoutStatus.planned,
        exercises: const [
          Exercise(
            name: 'Lat Pulldown',
            category: ExerciseCategory.strength,
            muscleGroup: MuscleGroup.back,
            setCount: 4,
            repetitionCount: 12,
          ),
          Exercise(
            name: 'Seated Cable Row',
            category: ExerciseCategory.strength,
            muscleGroup: MuscleGroup.back,
            setCount: 3,
            repetitionCount: 12,
          ),
          Exercise(
            name: 'Barbell Curl',
            category: ExerciseCategory.strength,
            muscleGroup: MuscleGroup.biceps,
            setCount: 3,
            repetitionCount: 12,
          ),
        ],
      ),
      ScheduledWorkout(
        date: DateTime(today.year, today.month, today.day + 2),
        title: 'Karın & Core',
        category: ExerciseCategory.core,
        estimatedMinutes: 30,
        status: WorkoutStatus.planned,
        exercises: const [
          Exercise(
            name: 'Plank',
            category: ExerciseCategory.core,
            setCount: 3,
            duration: 45,
            durationUnit: ExerciseDurationUnit.second,
          ),
          Exercise(
            name: 'Crunch',
            category: ExerciseCategory.core,
            setCount: 3,
            repetitionCount: 20,
          ),
          Exercise(
            name: 'Leg Raise',
            category: ExerciseCategory.core,
            setCount: 3,
            repetitionCount: 15,
          ),
        ],
      ),
    ];
  }

  @override
  void dispose() {
    _selectedDate.dispose();
    super.dispose();
  }
}

// Takvim kartı

class _CalendarCard extends StatelessWidget {
  const _CalendarCard({
    required this.visibleMonth,
    required this.selectedDate,
    required this.workoutsByDate,
    required this.onDateSelected,
    required this.onPreviousMonth,
    required this.onNextMonth,
  });

  final DateTime visibleMonth;
  final DateTime selectedDate;
  final Map<DateTime, ScheduledWorkout> workoutsByDate;

  final ValueChanged<DateTime> onDateSelected;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;

  final _strings = const AppStrings();

  final double _itemSpacing = 12;
  final double _dayHeight = 38;

  @override
  Widget build(BuildContext context) {
    return _CalendarSectionCard(
      child: Column(
        children: [
          _buildMonthHeader(context),
          SizedBox(height: _itemSpacing),
          _buildWeekDays(context),
          SizedBox(height: _itemSpacing),
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppAnimationDuration.navigation,
            switchInCurve: AppAnimationCurve.entrance,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                alignment: Alignment.topCenter,
                children: [
                  for (final child in previousChildren)
                    IgnorePointer(child: ExcludeSemantics(child: child)),
                  if (currentChild != null) currentChild,
                ],
              );
            },
            child: KeyedSubtree(
              key: ValueKey(visibleMonth),
              child: _buildCalendarGrid(),
            ),
          ),
          const Divider(height: 24),
          _buildStatusLegend(),
        ],
      ),
    );
  }

  Widget _buildMonthHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppAnimationDuration.normal,
            layoutBuilder: (currentChild, previousChildren) => Stack(
              alignment: Alignment.centerLeft,
              children: [
                ...previousChildren,
                if (currentChild != null) currentChild,
              ],
            ),
            child: Text(
              '${_strings.monthNames[visibleMonth.month - 1]} '
              '${visibleMonth.year}',
              key: ValueKey(visibleMonth),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        _CalendarArrowButton(
          icon: Icons.chevron_left,
          onPressed: onPreviousMonth,
        ),
        const SizedBox(width: 8),
        _CalendarArrowButton(icon: Icons.chevron_right, onPressed: onNextMonth),
      ],
    );
  }

  Widget _buildWeekDays(BuildContext context) {
    return Row(
      children: _strings.shortDayNames.map((day) {
        return Expanded(
          child: Text(
            day,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        );
      }).toList(),
    );
  }

  Widget _buildCalendarGrid() {
    final firstWeekday = visibleMonth.weekday - 1;
    final daysInMonth = DateUtils.getDaysInMonth(
      visibleMonth.year,
      visibleMonth.month,
    );
    final today = DateUtils.dateOnly(DateTime.now());

    return GridView.builder(
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisExtent: _dayHeight,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
      ),
      itemCount: 42,
      itemBuilder: (context, index) => _buildCalendarDay(
        index,
        firstWeekday: firstWeekday,
        daysInMonth: daysInMonth,
        today: today,
      ),
    );
  }

  Widget _buildCalendarDay(
    int index, {
    required int firstWeekday,
    required int daysInMonth,
    required DateTime today,
  }) {
    final int day = index - firstWeekday + 1;

    if (day < 1 || day > daysInMonth) {
      return const SizedBox.shrink();
    }

    final DateTime date = DateTime(visibleMonth.year, visibleMonth.month, day);

    return _CalendarDay(
      date: date,
      isSelected: DateUtils.isSameDay(date, selectedDate),
      isToday: DateUtils.isSameDay(date, today),
      status: workoutsByDate[date]?.status,
      onTap: () => onDateSelected(date),
    );
  }

  Widget _buildStatusLegend() {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 14,
      runSpacing: 8,
      children: WorkoutStatus.values
          .map((status) => _WorkoutLegendItem(status: status))
          .toList(),
    );
  }

}

// Tek bir takvim günü

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.date,
    required this.isSelected,
    required this.isToday,
    required this.status,
    required this.onTap,
  });

  final DateTime date;
  final bool isSelected;
  final bool isToday;
  final WorkoutStatus? status;
  final VoidCallback onTap;

  final double _radius = 8;
  final double _dotSize = 5;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.fast,
      curve: AppAnimationCurve.smooth,
      decoration: BoxDecoration(
        color: isSelected ? colorScheme.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(_radius),
        border: _buildBorder(context),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(_radius),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: _buildContent(context)),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          date.day.toString(),
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        const SizedBox(height: 3),
        _buildStatusDot(context),
      ],
    );
  }

  Widget _buildStatusDot(BuildContext context) {
    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.fast,
      curve: AppAnimationCurve.smooth,
      width: _dotSize,
      height: _dotSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: _getDotColor(context),
      ),
    );
  }

  Color _getDotColor(BuildContext context) {
    if (status == null) {
      return Colors.transparent;
    }

    if (isSelected) {
      return Theme.of(context).colorScheme.onPrimary;
    }

    return _WorkoutStatusColor.resolve(context, status!);
  }

  Border? _buildBorder(BuildContext context) {
    if (isToday && !isSelected) {
      return Border.all(color: Theme.of(context).colorScheme.primary);
    }

    return null;
  }
}

// Ay değiştirme butonları

class _CalendarArrowButton extends StatelessWidget {
  const _CalendarArrowButton({required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ScaleTapAnimation(
      pressedScale: 0.90,
      child: Material(
        color: colorScheme.onSurface.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(10),
        child: IconButton(
          onPressed: onPressed,
          visualDensity: VisualDensity.compact,
          icon: Icon(icon, color: colorScheme.primary),
        ),
      ),
    );
  }
}

// Antrenman durum renkleri

class _WorkoutStatusColor {
  const _WorkoutStatusColor._();

  static Color resolve(BuildContext context, WorkoutStatus status) {
    final colorScheme = Theme.of(context).colorScheme;

    switch (status) {
      case WorkoutStatus.completed:
        return colorScheme.primary;

      case WorkoutStatus.planned:
        return colorScheme.onSurfaceVariant;

      case WorkoutStatus.missed:
        return colorScheme.error;
    }
  }
}

// Takvim durum açıklamaları

class _WorkoutLegendItem extends StatelessWidget {
  const _WorkoutLegendItem({required this.status});

  final WorkoutStatus status;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.circle,
          size: 8,
          color: _WorkoutStatusColor.resolve(context, status),
        ),
        const SizedBox(width: 5),
        Text(status.title, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

// Seçilen günün programı

class _DailyProgramView extends StatelessWidget {
  const _DailyProgramView({super.key, required this.date, required this.workout});

  final DateTime date;
  final ScheduledWorkout? workout;

  final _strings = const AppStrings();
  final double _sectionSpacing = 12;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildDateHeader(context),
        SizedBox(height: _sectionSpacing),
        Expanded(child: _buildContent()),
      ],
    );
  }

  Widget _buildDateHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${date.day} '
                '${_strings.monthNames[date.month - 1]}',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                _strings.dayNames[date.weekday - 1],
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        if (workout != null) _WorkoutStatusBadge(status: workout!.status),
      ],
    );
  }

  Widget _buildContent() {
    return ListView(
      key: ValueKey(date),
      padding: EdgeInsets.zero,
      children: [
        if (workout == null)
          const _RestDayCard()
        else
          _DailyWorkoutCard(workout: workout!),
      ],
    );
  }
}

// Antrenman durum etiketi

class _WorkoutStatusBadge extends StatelessWidget {
  const _WorkoutStatusBadge({required this.status});

  final WorkoutStatus status;

  @override
  Widget build(BuildContext context) {
    final Color color = _WorkoutStatusColor.resolve(context, status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.title,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: color),
      ),
    );
  }
}

// Dinlenme günü kartı

class _RestDayCard extends StatelessWidget {
  const _RestDayCard();

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return _CalendarSectionCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(
                begin: MediaQuery.disableAnimationsOf(context) ? 1.0 : 0.75,
                end: 1.0,
              ),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppAnimationDuration.slow,
              curve: AppAnimationCurve.softBounce,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Icon(
                Icons.self_improvement,
                size: 48,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _strings.restDay,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _strings.restDayDescription,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

// Günlük antrenman kartı

class _DailyWorkoutCard extends StatelessWidget {
  const _DailyWorkoutCard({required this.workout});

  final ScheduledWorkout workout;
  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return _CalendarSectionCard(
      child: Column(
        children: [
          _buildWorkoutHeader(context),
          const Divider(height: 28),
          _buildWorkoutStatistics(),
          const Divider(height: 28),
          _buildExerciseList(),
        ],
      ),
    );
  }

  Widget _buildWorkoutHeader(BuildContext context) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(_categoryIcon, color: primaryColor, size: 26),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                workout.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 4),
              Text(
                workout.category.title,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutStatistics() {
    return Row(
      children: [
        Expanded(
          child: _WorkoutStatistic(
            icon: Icons.format_list_numbered,
            title: _strings.exercise,
            value: workout.exerciseCount,
          ),
        ),
        Expanded(
          child: _WorkoutStatistic(
            icon: Icons.access_time,
            title: _strings.estimatedDuration,
            value: workout.estimatedMinutes,
            suffix: ' ${_strings.minute}',
          ),
        ),
        Expanded(
          child: _WorkoutStatistic(
            icon: Icons.layers_outlined,
            title: _strings.totalSets,
            value: workout.totalSets,
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseList() {
    return ListView.separated(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: workout.exercises.length,
      separatorBuilder: (context, index) {
        return const Divider(height: 16);
      },
      itemBuilder: (context, index) {
        return FadeSlideAnimation(
          delay: AppAnimationDuration.staggerInterval * (index > 3 ? 3 : index),
          child: _CalendarExerciseRow(
            exercise: workout.exercises[index],
            index: index,
          ),
        );
      },
    );
  }

  IconData get _categoryIcon {
    switch (workout.category) {
      case ExerciseCategory.strength:
        return Icons.fitness_center;

      case ExerciseCategory.cardio:
        return Icons.directions_run;

      case ExerciseCategory.core:
        return Icons.track_changes;

      case ExerciseCategory.explosivePower:
        return Icons.bolt_outlined;

      case ExerciseCategory.mobility:
        return Icons.self_improvement;
    }
  }
}

// Günlük antrenman istatistikleri

class _WorkoutStatistic extends StatelessWidget {
  const _WorkoutStatistic({
    required this.icon,
    required this.title,
    required this.value,
    this.suffix = '',
  });

  final IconData icon;
  final String title;
  final int value;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        TweenAnimationBuilder<int>(
          tween: IntTween(
            begin: MediaQuery.disableAnimationsOf(context) ? value : 0,
            end: value,
          ),
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.achievement,
          curve: AppAnimationCurve.entrance,
          builder: (context, animatedValue, child) => FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$animatedValue$suffix',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

// Günlük hareket satırı

class _CalendarExerciseRow extends StatelessWidget {
  const _CalendarExerciseRow({required this.exercise, required this.index});

  final Exercise exercise;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          (index + 1).toString().padLeft(2, '0'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            exercise.name,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          _exerciseDetails,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
      ],
    );
  }

  String get _exerciseDetails {
    final int? sets = exercise.setCount;
    final int? repetitions = exercise.repetitionCount;
    final int? duration = exercise.duration;
    final String unit = exercise.durationUnit?.title ?? '';

    if (sets != null && repetitions != null) {
      return '$sets × $repetitions';
    } else if (sets != null && duration != null) {
      return '$sets × $duration $unit';
    } else if (duration != null) {
      return '$duration $unit';
    } else if (repetitions != null) {
      return repetitions.toString();
    } else if (sets != null) {
      return sets.toString();
    }

    return '';
  }
}

// Sayfaya özel ortak kart tasarımı

class _CalendarSectionCard extends StatelessWidget {
  const _CalendarSectionCard({required this.child});

  final Widget child;

  final double _radius = 16;
  final double _padding = 12;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colorScheme.onSurface.withValues(alpha: 0.055),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.25)),
      ),
      child: Padding(padding: EdgeInsets.all(_padding), child: child),
    );
  }
}
