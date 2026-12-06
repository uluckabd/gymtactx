import 'package:flutter/material.dart';
import 'package:gymtactx/features/workout/view/active_workout_page.dart';
import 'package:gymtactx/features/workout/controller/workout_controller.dart';
import 'package:gymtactx/features/workout/view/free_workout_page.dart';
import 'package:gymtactx/features/workout/view/workout_history_page.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/app_page_transition.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../product/language/app_strings.dart';
import '../program/model/exercise.dart';
import 'model/workout_day_status.dart';
import 'model/workout_exercise.dart';
import 'model/workout_session.dart';
import 'model/workout_set.dart';
import 'widget/no_program_card.dart';
import 'widget/ongoing_workout_card.dart';
import 'widget/rest_day_card.dart';
import 'widget/workout_exercise_card.dart';
import 'widget/workout_overview_card.dart';

class WorkoutPage extends StatefulWidget {
  const WorkoutPage({super.key});

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  final _strings = const AppStrings();
  final List<WorkoutSession> _workoutHistory = [];

  final double _padding = 16;
  final double _sectionSpacing = 24;
  final double _itemSpacing = 10;

  late WorkoutController _controller;
  bool _isOpeningWorkout = false;
  bool _isOpeningFreeWorkout = false;

  WorkoutSession? _lastCompletedSession;

  // Geçici program durumu; ileride gerçek veriden gelecek.
  final bool _hasProgram = true;
  final bool _hasWorkoutScheduledToday = true;

  WorkoutSession get _session => _controller.session;

  WorkoutDayStatus get _dayStatus {
    if (_session.isOngoing) {
      return WorkoutDayStatus.ongoing;
    }

    if (!_hasProgram) {
      return WorkoutDayStatus.noProgram;
    }

    if (!_hasWorkoutScheduledToday) {
      return WorkoutDayStatus.restDay;
    }

    return WorkoutDayStatus.planned;
  }

  @override
  void initState() {
    super.initState();

    _controller = WorkoutController(
      session: _createSampleWorkout(),
      workoutHistory: _workoutHistory,
    );
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildBody());
  }

  AppBar _buildAppBar() {
    return AppBar(
      leading: const Icon(Icons.bolt),
      title: Text(_strings.workout),
      actions: [
        IconButton(
          onPressed: _handleHistory,
          tooltip: _strings.workoutHistory,
          icon: const Icon(Icons.history),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(_padding, _padding, _padding, 0),
            sliver: SliverList(
              delegate: SliverChildListDelegate(_buildWorkoutContent()),
            ),
          ),
          if (_dayStatus == WorkoutDayStatus.planned ||
              _dayStatus == WorkoutDayStatus.ongoing)
            SliverPadding(
              padding: EdgeInsets.symmetric(horizontal: _padding),
              sliver: _buildExerciseList(),
            ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              _padding,
              _sectionSpacing,
              _padding,
              _padding + 50,
            ),
            sliver: SliverToBoxAdapter(
              child: FadeSlideAnimation(
                delay: AppAnimationDuration.staggerInterval * 3,
                child: ScaleTapAnimation(
                  pressedScale: 0.97,
                  child: _buildLastWorkout(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildWorkoutContent() {
    switch (_dayStatus) {
      case WorkoutDayStatus.planned:
        return _buildPlannedWorkout();

      case WorkoutDayStatus.restDay:
        return _buildRestDay();

      case WorkoutDayStatus.noProgram:
        return [
          FadeSlideAnimation(
            child: NoProgramCard(onFreeWorkoutPressed: _handleFreeWorkout),
          ),
        ];

      case WorkoutDayStatus.ongoing:
        final controller = _controller;
        return _buildPlannedWorkout(
          header: ListenableBuilder(
            listenable: controller,
            builder: (context, child) {
              return OngoingWorkoutCard(
                session: controller.session,
                onResumePressed: _handleStartWorkout,
              );
            },
          ),
        );
    }
  }

  List<Widget> _buildPlannedWorkout({Widget? header}) {
    return [
      FadeSlideAnimation(
        key: ValueKey(_dayStatus),
        child: header ?? _buildOverviewCard(),
      ),

      SizedBox(height: _sectionSpacing),

      FadeSlideAnimation(
        delay: AppAnimationDuration.staggerInterval,
        child: _buildSectionHeader(),
      ),

      SizedBox(height: _itemSpacing),
    ];
  }

  List<Widget> _buildRestDay() {
    return [
      FadeSlideAnimation(
        child: RestDayCard(
          nextWorkoutTitle: 'Göğüs & Triceps',
          nextWorkoutDate: _strings.tomorrow,
          onFreeWorkoutPressed: _handleFreeWorkout,
        ),
      ),

      SizedBox(height: _sectionSpacing),

      FadeSlideAnimation(
        delay: AppAnimationDuration.staggerInterval,
        child: _buildRestDayRecommendations(),
      ),
    ];
  }

  Widget _buildRestDayRecommendations() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.todayRecommendations,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        SizedBox(height: _itemSpacing),
        _RestRecommendationCard(
          icon: Icons.directions_walk,
          title: _strings.lightWalking,
        ),
        SizedBox(height: _itemSpacing),
        _RestRecommendationCard(
          icon: Icons.self_improvement,
          title: _strings.stretching,
        ),
        SizedBox(height: _itemSpacing),
        _RestRecommendationCard(
          icon: Icons.water_drop_outlined,
          title: _strings.waterConsumption,
        ),
        SizedBox(height: _itemSpacing),
        _RestRecommendationCard(
          icon: Icons.nightlight_round,
          title: _strings.qualitySleep,
        ),
      ],
    );
  }

  // Bugünün antrenmanı

  Widget _buildOverviewCard() {
    return WorkoutOverviewCard(
      session: _session,
      onStartPressed: _handleStartWorkout,
    );
  }

  // Antrenman içeriği başlığı

  Widget _buildSectionHeader() {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            _strings.workoutContent,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          _strings.exerciseCount(_session.exerciseCount),
          style: textTheme.bodySmall,
        ),
      ],
    );
  }

  // Hareket listesi

  Widget _buildExerciseList() {
    final exercises = _session.exercises;
    final indices = <Key, int>{
      for (int index = 0; index < exercises.length; index++)
        ObjectKey(exercises[index]): index * 2,
    };

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          if (index.isOdd) return SizedBox(height: _itemSpacing);

          final exerciseIndex = index ~/ 2;
          final workoutExercise = exercises[exerciseIndex];
          final delayIndex = exerciseIndex > 2 ? 2 : exerciseIndex;
          return FadeSlideAnimation(
            key: ObjectKey(workoutExercise),
            delay: AppAnimationDuration.staggerInterval * (delayIndex + 1),
            child: ScaleTapAnimation(
              pressedScale: 0.97,
              child: WorkoutExerciseCard(
                workoutExercise: workoutExercise,
                onTap: () => _handleExerciseDetail(workoutExercise),
              ),
            ),
          );
        },
        childCount: exercises.isEmpty ? 0 : exercises.length * 2 - 1,
        findChildIndexCallback: (key) => indices[key],
      ),
    );
  }

  // Son antrenman

  Widget _buildLastWorkout() {
    final workout = _lastCompletedSession;

    return _LastWorkoutCard(
      title: workout?.title ?? 'Göğüs & Triceps',
      date: workout != null ? _strings.today : _strings.dayAndMonth(28, 11),
      durationMinutes: workout?.elapsedDuration.inMinutes ?? 54,
      onTap: _handleHistory,
    );
  }

  // Yönlendirme işlemleri

  Future<void> _handleStartWorkout() async {
    if (_isOpeningWorkout || !mounted) return;

    _isOpeningWorkout = true;

    try {
      if (_session.status == WorkoutSessionStatus.notStarted) {
        _controller.startWorkout();

        if (_session.isOngoing) {
          setState(() {});
        }
      }

      if (!_session.isOngoing) return;

      final controller = _controller;

      final route = AppPageTransition<bool>(
        page: ActiveWorkoutPage(controller: controller),
      );

      final saved = await Navigator.of(context).push<bool>(route);

      await route.completed;

      if (!mounted || !identical(controller, _controller)) {
        return;
      }

      if (saved == true) {
        _handleWorkoutSaved();
      } else {
        setState(() {});
      }
    } finally {
      _isOpeningWorkout = false;
    }
  }

  void _replaceController(WorkoutSession session) {
    final oldController = _controller;

    setState(() {
      _controller = WorkoutController(
        session: session,
        workoutHistory: _workoutHistory,
      );
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      oldController.dispose();
    });
  }

  void _handleWorkoutSaved() {
    final completedSession = _controller.session;

    _lastCompletedSession = completedSession;
    _workoutHistory.insert(0, completedSession);

    _replaceController(_createSampleWorkout());

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(_strings.workoutSaved)));
  }

  Future<void> _handleFreeWorkout() async {
    if (_isOpeningFreeWorkout || _isOpeningWorkout || _session.isOngoing) {
      return;
    }

    _isOpeningFreeWorkout = true;

    try {
      final route = AppPageTransition<WorkoutSession>(
        page: const FreeWorkoutPage(),
      );

      final session = await Navigator.of(context).push<WorkoutSession>(route);

      await route.completed;

      if (!mounted || session == null || _session.isOngoing) {
        return;
      }

      _replaceController(session);

      await _handleStartWorkout();
    } finally {
      _isOpeningFreeWorkout = false;
    }
  }

  void _handleHistory() {
    Navigator.of(context).push(
      AppPageTransition<void>(
        page: WorkoutHistoryPage(workouts: List.unmodifiable(_workoutHistory)),
      ),
    );
  }

  void _handleExerciseDetail(WorkoutExercise workoutExercise) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) {
        return _WorkoutExerciseDetail(workoutExercise: workoutExercise);
      },
    );
  }

  // Geçici örnek antrenman verileri

  WorkoutSession _createSampleWorkout() {
    return WorkoutSession(
      title: 'Sırt & Biceps',
      programName: 'Kas Gelişim Programı',
      trainerName: 'Ahmet Hoca',
      type: WorkoutSessionType.planned,
      estimatedMinutes: 60,
      exercises: [
        _createWorkoutExercise(
          name: 'Lat Pulldown',
          muscleGroup: MuscleGroup.back,
          setCount: 4,
          repetitions: 12,
          weight: 45,
        ),
        _createWorkoutExercise(
          name: 'Seated Cable Row',
          muscleGroup: MuscleGroup.back,
          setCount: 3,
          repetitions: 12,
          weight: 40,
        ),
        _createWorkoutExercise(
          name: 'Dumbbell Row',
          muscleGroup: MuscleGroup.back,
          setCount: 3,
          repetitions: 10,
          weight: 20,
        ),
        _createWorkoutExercise(
          name: 'Barbell Curl',
          muscleGroup: MuscleGroup.biceps,
          setCount: 3,
          repetitions: 12,
          weight: 25,
        ),
        _createWorkoutExercise(
          name: 'Hammer Curl',
          muscleGroup: MuscleGroup.biceps,
          setCount: 3,
          repetitions: 12,
          weight: 12,
        ),
      ],
    );
  }

  WorkoutExercise _createWorkoutExercise({
    required String name,
    required MuscleGroup muscleGroup,
    required int setCount,
    required int repetitions,
    required double weight,
  }) {
    return WorkoutExercise(
      exercise: Exercise(
        name: name,
        category: ExerciseCategory.strength,
        muscleGroup: muscleGroup,
        setCount: setCount,
        repetitionCount: repetitions,
      ),
      recommendedSetCount: setCount,
      recommendedRepetitions: repetitions,
      recommendedWeight: weight,
      sets: List.generate(setCount, (index) {
        return WorkoutSet(weight: weight, repetitions: repetitions);
      }),
    );
  }
}

// Son antrenman kartı

class _LastWorkoutCard extends StatelessWidget {
  const _LastWorkoutCard({
    required this.title,
    required this.date,
    required this.durationMinutes,
    required this.onTap,
  });

  final String title;
  final String date;
  final int durationMinutes;
  final VoidCallback onTap;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.onSurface.withValues(alpha: 0.055),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildHeader(context),
              const SizedBox(height: 8),
              const Divider(),
              const SizedBox(height: 8),
              _buildInformation(context),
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
        Icon(Icons.history, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          _strings.lastWorkout,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              Text(
                _strings.workoutSubtitle(date, durationMinutes),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        Text(
          _strings.completedWorkout,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}

// Hareket detay penceresi

class _WorkoutExerciseDetail extends StatelessWidget {
  const _WorkoutExerciseDetail({required this.workoutExercise});

  final WorkoutExercise workoutExercise;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              workoutExercise.exercise.name,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            _buildVideoPlaceholder(context),
            const SizedBox(height: 16),
            Text(
              _strings.trainerRecommendation,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            IgnorePointer(
              child: WorkoutExerciseCard(
                workoutExercise: workoutExercise,
                onTap: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPlaceholder(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.play_circle_outline,
              size: 56,
              color: colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(_strings.exerciseVideo),
          ],
        ),
      ),
    );
  }
}

class _RestRecommendationCard extends StatelessWidget {
  const _RestRecommendationCard({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: theme.colorScheme.onSurface.withValues(alpha: 0.055),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Icon(icon, color: theme.colorScheme.primary),
        title: Text(title, style: theme.textTheme.titleSmall),
      ),
    );
  }
}
