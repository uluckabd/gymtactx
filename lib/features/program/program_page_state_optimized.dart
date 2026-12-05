import 'package:flutter/material.dart';
import 'package:gymtactx/features/program/model/exercise.dart';
import 'package:gymtactx/features/program/model/training_program.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class ProgramPage extends StatefulWidget {
  const ProgramPage({super.key});

  @override
  State<ProgramPage> createState() => _ProgramPageState();
}

class _ProgramPageState extends State<ProgramPage>
    with SingleTickerProviderStateMixin {
  final _strings = const AppStrings();

  late final TabController _tabController;

  final double _horizontalPadding = 16;
  final double _verticalPadding = 16;
  final double _sectionSpacing = 16;

  late final Map<ExerciseCategory, List<Exercise>> _categoryExercises;
  late final Map<MuscleGroup, List<Exercise>> _strengthGroups;
  late final List<MuscleGroup> _muscleGroups;
  late final Map<Key, int> _groupIndices;
  late final List<Widget> _categoryViews;

  // Geçici program verileri

  final TrainingProgram _program = const TrainingProgram(
    name: 'Kas Gelişim Programı',
    trainerName: 'Ahmet Hoca',
    durationWeeks: 8,
    exercises: [
      Exercise(
        name: 'Bench Press',
        category: ExerciseCategory.strength,
        muscleGroup: MuscleGroup.chest,
        setCount: 4,
        repetitionCount: 12,
      ),
      Exercise(
        name: 'Incline Dumbbell Press',
        category: ExerciseCategory.strength,
        muscleGroup: MuscleGroup.chest,
        setCount: 3,
        repetitionCount: 10,
      ),
      Exercise(
        name: 'Cable Fly',
        category: ExerciseCategory.strength,
        muscleGroup: MuscleGroup.chest,
        setCount: 3,
        repetitionCount: 15,
      ),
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
        name: 'Shoulder Press',
        category: ExerciseCategory.strength,
        muscleGroup: MuscleGroup.shoulder,
        setCount: 4,
        repetitionCount: 10,
      ),
      Exercise(
        name: 'Lateral Raise',
        category: ExerciseCategory.strength,
        muscleGroup: MuscleGroup.shoulder,
        setCount: 3,
        repetitionCount: 15,
      ),
      Exercise(
        name: 'Barbell Curl',
        category: ExerciseCategory.strength,
        muscleGroup: MuscleGroup.biceps,
        setCount: 3,
        repetitionCount: 12,
      ),
      Exercise(
        name: 'Triceps Pushdown',
        category: ExerciseCategory.strength,
        muscleGroup: MuscleGroup.triceps,
        setCount: 3,
        repetitionCount: 12,
      ),
      Exercise(
        name: 'Wrist Curl',
        category: ExerciseCategory.strength,
        muscleGroup: MuscleGroup.forearm,
        setCount: 3,
        repetitionCount: 15,
      ),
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

      // Kardiyo hareketleri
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
      Exercise(
        name: 'Jump Rope',
        category: ExerciseCategory.cardio,
        duration: 5,
        durationUnit: ExerciseDurationUnit.minute,
      ),

      // Core hareketleri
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

      // Patlayıcı güç hareketleri
      Exercise(
        name: 'Box Jump',
        category: ExerciseCategory.explosivePower,
        setCount: 3,
        repetitionCount: 8,
      ),
      Exercise(
        name: 'Power Clean',
        category: ExerciseCategory.explosivePower,
        setCount: 4,
        repetitionCount: 5,
      ),
      Exercise(
        name: 'Medicine Ball Slam',
        category: ExerciseCategory.explosivePower,
        setCount: 3,
        repetitionCount: 10,
      ),

      // Mobilite hareketleri
      Exercise(
        name: 'Shoulder Mobility',
        category: ExerciseCategory.mobility,
        duration: 5,
        durationUnit: ExerciseDurationUnit.minute,
      ),
      Exercise(
        name: 'Hip Mobility',
        category: ExerciseCategory.mobility,
        duration: 5,
        durationUnit: ExerciseDurationUnit.minute,
      ),
      Exercise(
        name: 'Hamstring Stretch',
        category: ExerciseCategory.mobility,
        setCount: 3,
        duration: 30,
        durationUnit: ExerciseDurationUnit.second,
      ),
    ],
  );

  @override
  void initState() {
    super.initState();

    _prepareProgramData();

    _tabController = TabController(
      length: ExerciseCategory.values.length,
      vsync: this,
      animationDuration: AppAnimationDuration.pageTransition,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildBody());
  }

  AppBar _buildAppBar() {
    return AppBar(title: Text(_strings.myProgram));
  }

  Widget _buildBody() {
    return SafeArea(
      child: Column(
        children: [
          FadeSlideAnimation(child: _buildProgramHeader()),
          FadeSlideAnimation(
            delay: AppAnimationDuration.staggerInterval,
            child: _buildTabBar(),
          ),
          Expanded(child: _buildTabBarView()),
        ],
      ),
    );
  }

  Widget _buildProgramHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        _horizontalPadding,
        _verticalPadding,
        _horizontalPadding,
        _sectionSpacing,
      ),
      child: _ProgramInformationCard(program: _program),
    );
  }

  Widget _buildTabBar() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: _horizontalPadding),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: Theme.of(context).colorScheme.primary,
          borderRadius: BorderRadius.circular(24),
        ),
        labelColor: Theme.of(context).colorScheme.onPrimary,
        unselectedLabelColor: Theme.of(context).colorScheme.onSurfaceVariant,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600),
        tabs: ExerciseCategory.values
            .map((category) => Tab(text: category.title))
            .toList(),
      ),
    );
  }

  void _prepareProgramData() {
    final categories = <ExerciseCategory, List<Exercise>>{};
    final strengthGroups = <MuscleGroup, List<Exercise>>{};

    for (final exercise in _program.exercises) {
      (categories[exercise.category] ??= <Exercise>[]).add(exercise);
      final group = exercise.muscleGroup;
      if (exercise.category == ExerciseCategory.strength && group != null) {
        (strengthGroups[group] ??= <Exercise>[]).add(exercise);
      }
    }

    _categoryExercises = Map.unmodifiable({
      for (final entry in categories.entries)
        entry.key: List<Exercise>.unmodifiable(entry.value),
    });
    _strengthGroups = Map.unmodifiable({
      for (final entry in strengthGroups.entries)
        entry.key: List<Exercise>.unmodifiable(entry.value),
    });
    _muscleGroups = List.unmodifiable(
      MuscleGroup.values.where(_strengthGroups.containsKey),
    );
    _groupIndices = Map.unmodifiable({
      for (int index = 0; index < _muscleGroups.length; index++)
        ValueKey(_muscleGroups[index]): index,
    });

    _categoryViews = [
      for (final category in ExerciseCategory.values)
        _ExerciseCategoryView(
          key: ValueKey(category),
          category: category,
          exercises: _categoryExercises[category] ?? const <Exercise>[],
          groupedExercises: _strengthGroups,
          groups: _muscleGroups,
          groupIndices: _groupIndices,
        ),
    ];
  }

  Widget _buildTabBarView() {
    return TabBarView(controller: _tabController, children: _categoryViews);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

// Program bilgi kartı

class _ProgramInformationCard extends StatelessWidget {
  const _ProgramInformationCard({required this.program});

  final TrainingProgram program;
  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return _ProgramCard(
      child: Column(
        children: [
          _buildHeader(context),
          const Divider(height: 32),
          _buildProgramDetails(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        const _ProgramIcon(icon: Icons.assignment_outlined, size: 56),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _strings.activeProgram,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 4),
              Text(
                program.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProgramDetails() {
    return Row(
      children: [
        Expanded(
          child: _ProgramDetail(
            icon: Icons.person_outline,
            title: _strings.trainer,
            value: program.trainerName,
          ),
        ),
        Expanded(
          child: _ProgramDetail(
            icon: Icons.calendar_month_outlined,
            title: _strings.programDuration,
            value: '${program.durationWeeks} ${_strings.week}',
          ),
        ),
      ],
    );
  }
}

// Antrenör ve program süresi bilgileri

class _ProgramDetail extends StatelessWidget {
  const _ProgramDetail({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 6),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ],
    );
  }
}

// Ortak program kartı

class _ProgramCard extends StatelessWidget {
  const _ProgramCard({required this.child});

  final Widget child;

  final double _radius = 16;
  final double _padding = 16;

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

// Ortak ikon kutusu

class _ProgramIcon extends StatelessWidget {
  const _ProgramIcon({required this.icon, this.size = 44});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.75, end: 1.0),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppAnimationDuration.slow,
        curve: AppAnimationCurve.softBounce,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Icon(icon, color: primaryColor, size: size * 0.55),
      ),
    );
  }
}

// Her kategori için kullanılan ortak sayfa

class _ExerciseCategoryView extends StatelessWidget {
  const _ExerciseCategoryView({
    super.key,
    required this.category,
    required this.exercises,
    required this.groupedExercises,
    required this.groups,
    required this.groupIndices,
  });

  final ExerciseCategory category;
  final List<Exercise> exercises;
  final Map<MuscleGroup, List<Exercise>> groupedExercises;
  final List<MuscleGroup> groups;
  final Map<Key, int> groupIndices;

  final _strings = const AppStrings();

  final double _horizontalPadding = 16;
  final double _itemSpacing = 12;

  @override
  Widget build(BuildContext context) {
    if (exercises.isEmpty) {
      return FadeSlideAnimation(child: _buildEmptyState(context));
    }

    return Padding(
      padding: EdgeInsets.all(_horizontalPadding),
      child: Column(
        children: [
          FadeSlideAnimation(
            child: _buildCategoryHeader(context, exercises.length),
          ),
          SizedBox(height: _itemSpacing),
          Expanded(child: _buildCategoryContent()),
        ],
      ),
    );
  }

  Widget _buildCategoryHeader(BuildContext context, int exerciseCount) {
    return Row(
      children: [
        Expanded(
          child: Text(
            '${category.title} ${_strings.exercises}',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.counter,
          child: Text(
            '$exerciseCount ${_strings.exercise}',
            key: ValueKey(exerciseCount),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryContent() {
    if (category == ExerciseCategory.strength) {
      return _buildMuscleGroups();
    }

    return _ExerciseListCard(exercises: exercises, category: category);
  }

  Widget _buildMuscleGroups() {
    return ListView.builder(
      key: PageStorageKey(category),
      padding: EdgeInsets.zero,
      itemCount: groups.length,
      findChildIndexCallback: (key) => groupIndices[key],
      itemBuilder: (context, index) {
        final muscleGroup = groups[index];
        return FadeSlideAnimation(
          key: ValueKey(muscleGroup),
          delay: AppAnimationDuration.staggerInterval * (index > 4 ? 4 : index),
          child: Padding(
            padding: EdgeInsets.only(bottom: _itemSpacing),
            child: _MuscleGroupCard(
              muscleGroup: muscleGroup,
              exercises: groupedExercises[muscleGroup]!,
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.assignment_outlined,
            size: 48,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            _strings.noExercises,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

// Açılır kapanır kas grubu kartı

class _MuscleGroupCard extends StatelessWidget {
  const _MuscleGroupCard({required this.muscleGroup, required this.exercises});

  final MuscleGroup muscleGroup;
  final List<Exercise> exercises;

  final _strings = const AppStrings();
  final double _radius = 16;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ExpansionTile(
      key: PageStorageKey(muscleGroup),
      initiallyExpanded: false,
      maintainState: false,
      expansionAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : AnimationStyle(
              duration: AppAnimationDuration.normal,
              curve: AppAnimationCurve.smooth,
            ),
      backgroundColor: colorScheme.onSurface.withValues(alpha: 0.055),
      collapsedBackgroundColor: colorScheme.onSurface.withValues(alpha: 0.055),
      iconColor: colorScheme.primary,
      collapsedIconColor: colorScheme.primary,
      textColor: colorScheme.primary,
      shape: _buildBorder(colorScheme.primary),
      collapsedShape: _buildBorder(colorScheme.outline.withValues(alpha: 0.25)),
      tilePadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      leading: const _ProgramIcon(icon: Icons.fitness_center),
      title: Text(
        muscleGroup.title,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text('${exercises.length} ${_strings.exercise}'),
      children: [
        const Divider(),
        _MuscleExerciseRows(exercises: exercises),
      ],
    );
  }

  RoundedRectangleBorder _buildBorder(Color color) {
    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
      side: BorderSide(color: color),
    );
  }
}

// Kapalı kas gruplarının hareket satırları oluşturulmaz.
class _MuscleExerciseRows extends StatelessWidget {
  const _MuscleExerciseRows({required this.exercises});

  final List<Exercise> exercises;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (int index = 0; index < exercises.length; index++) ...[
          _ExerciseRow(exercise: exercises[index], index: index),
          if (index < exercises.length - 1) const Divider(),
        ],
      ],
    );
  }
}

// Kuvvet dışındaki kategorilerin hareket kartı

class _ExerciseListCard extends StatelessWidget {
  const _ExerciseListCard({required this.exercises, required this.category});

  final List<Exercise> exercises;
  final ExerciseCategory category;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return CustomScrollView(
      key: PageStorageKey(category),
      slivers: [
        DecoratedSliver(
          decoration: ShapeDecoration(
            color: colorScheme.onSurface.withValues(alpha: 0.055),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: colorScheme.outline.withValues(alpha: 0.25),
              ),
            ),
          ),
          sliver: SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate((context, index) {
                return Column(
                  children: [
                    FadeSlideAnimation(
                      key: ValueKey(index),
                      delay:
                          AppAnimationDuration.staggerInterval *
                          (index > 4 ? 4 : index),
                      child: _ExerciseRow(
                        exercise: exercises[index],
                        icon: _categoryIcon,
                      ),
                    ),
                    if (index < exercises.length - 1) const Divider(height: 24),
                  ],
                );
              }, childCount: exercises.length),
            ),
          ),
        ),
      ],
    );
  }

  IconData get _categoryIcon {
    switch (category) {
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

// Tek hareketi gösteren ortak widget

class _ExerciseRow extends StatelessWidget {
  const _ExerciseRow({required this.exercise, this.index, this.icon});

  final Exercise exercise;
  final int? index;
  final IconData? icon;

  final double _itemSpacing = 12;

  @override
  Widget build(BuildContext context) {
    final details = _exerciseDetails;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          _buildLeading(context),
          SizedBox(width: _itemSpacing),
          Expanded(
            child: Text(
              exercise.name,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          SizedBox(width: _itemSpacing),
          if (details.isNotEmpty) _buildExerciseDetails(context, details),
          _buildVideoButton(context),
        ],
      ),
    );
  }

  Widget _buildVideoButton(BuildContext context) {
    return ScaleTapAnimation(
      pressedScale: 0.90,
      child: IconButton(
        onPressed: () => _handleVideo(context),
        tooltip: const AppStrings().exerciseVideo,
        icon: Icon(
          Icons.play_circle_outline,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }

  void _handleVideo(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      sheetAnimationStyle: MediaQuery.disableAnimationsOf(context)
          ? AnimationStyle.noAnimation
          : AnimationStyle(
              duration: AppAnimationDuration.pageTransition,
              reverseDuration: AppAnimationDuration.navigation,
            ),
      builder: (context) {
        return _ExerciseVideoSheet(exercise: exercise);
      },
    );
  }

  Widget _buildLeading(BuildContext context) {
    if (icon != null) {
      return _ProgramIcon(icon: icon!);
    }

    if (index != null) {
      return Text(
        (index! + 1).toString().padLeft(2, '0'),
        style: Theme.of(context).textTheme.bodySmall,
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildExerciseDetails(BuildContext context, String details) {
    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: primaryColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        details,
        style: Theme.of(
          context,
        ).textTheme.labelLarge?.copyWith(color: primaryColor),
      ),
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

class _ExerciseVideoSheet extends StatelessWidget {
  const _ExerciseVideoSheet({required this.exercise});

  final Exercise exercise;
  final _strings = const AppStrings();

  final double _padding = 16;
  final double _sectionSpacing = 16;
  final double _radius = 12;
  final double _videoAspectRatio = 16 / 9;
  final double _playIconSize = 56;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.all(_padding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FadeSlideAnimation(child: _buildHeader(context)),
            SizedBox(height: _sectionSpacing),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval,
              child: _buildVideoArea(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            exercise.name,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        ScaleTapAnimation(
          pressedScale: 0.90,
          child: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoArea(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AspectRatio(
      aspectRatio: _videoAspectRatio,
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: BorderRadius.circular(_radius),
          border: Border.all(color: colorScheme.outline),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              onPressed: _handlePlayVideo,
              iconSize: _playIconSize,
              icon: Icon(Icons.play_circle_outline, color: colorScheme.primary),
            ),
            Text(
              _strings.videoPlaceholder,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  void _handlePlayVideo() {
    // Video oynatma işlemi daha sonra eklenecek.
  }
}
