import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/language/app_strings.dart';
import '../controller/explore_favorites_controller.dart';
import '../model/exercise_detail.dart';
import '../model/workout_template.dart';
import '../widget/explore_favorite_button.dart';

class WorkoutTemplateDetailPage extends StatelessWidget {
  const WorkoutTemplateDetailPage({super.key, required this.program});

  final WorkoutTemplate program;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FadeSlideAnimation(child: _buildProgramImage(context)),
            const SizedBox(height: 20),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 1,
              child: _buildHeader(context),
            ),
            const SizedBox(height: 20),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 2,
              child: _buildSummaryCards(),
            ),
            const SizedBox(height: 24),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 3,
              child: _buildDescription(context),
            ),
            const SizedBox(height: 24),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 4,
              child: _buildWorkoutDays(context),
            ),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    final controller = ExploreFavoritesController.instance;

    return AppBar(
      title: Text(_strings.programDetail),
      centerTitle: true,
      actions: [
        ExploreFavoriteButton(
          isFavorite: () => controller.isProgramFavorite(program.id),
          onTap: () => controller.toggleProgram(program.id),
        ),
      ],
    );
  }

  Widget _buildProgramImage(BuildContext context) {
    final String? imagePath = program.imagePath;

    if (imagePath == null || imagePath.isEmpty) {
      return _buildPlaceholder(context);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        imagePath,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded ||
              MediaQuery.disableAnimationsOf(context)) {
            return child;
          }
          return AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: AppAnimationDuration.cardEntrance,
            curve: AppAnimationCurve.entrance,
            child: child,
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder(context);
        },
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.20),
            theme.colorScheme.surface,
          ],
        ),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0.70, end: 1.0),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppAnimationDuration.slow,
        curve: AppAnimationCurve.softBounce,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: Icon(
          Icons.fitness_center_rounded,
          size: 72,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          program.title,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${program.difficulty.title} · ${program.goal.title}',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: _TemplateSummaryCard(
            icon: Icons.calendar_today_outlined,
            value: program.daysPerWeek,
            title: _strings.daysPerWeek,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _TemplateSummaryCard(
            icon: Icons.schedule_rounded,
            value: program.durationWeeks,
            title: _strings.week,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _TemplateSummaryCard(
            icon: Icons.fitness_center_rounded,
            value: program.exerciseCount,
            title: _strings.exercises,
          ),
        ),
      ],
    );
  }

  Widget _buildDescription(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.programDescription,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          program.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.6,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildWorkoutDays(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.workoutDays,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: program.workoutDays.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final day = program.workoutDays[index];
            return FadeSlideAnimation(
              key: ValueKey(day.dayNumber),
              delay:
                  AppAnimationDuration.staggerInterval *
                  (index > 4 ? 4 : index),
              child: _TemplateWorkoutDayCard(
                day: day,
                initiallyExpanded: index == 0,
              ),
            );
          },
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}

// Program özet kartı

class _TemplateSummaryCard extends StatelessWidget {
  const _TemplateSummaryCard({
    required this.icon,
    required this.value,
    required this.title,
  });

  final IconData icon;
  final int value;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: 110,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: theme.colorScheme.primary, size: 23),
          const SizedBox(height: 6),
          TweenAnimationBuilder<int>(
            tween: IntTween(begin: 0, end: value),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppAnimationDuration.achievement,
            curve: AppAnimationCurve.entrance,
            builder: (context, animatedValue, child) => Text(
              '$animatedValue',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Flexible(
            child: Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall,
            ),
          ),
        ],
      ),
    );
  }
}

// Açılıp kapanabilen antrenman günü kartı

class _TemplateWorkoutDayCard extends StatelessWidget {
  const _TemplateWorkoutDayCard({
    required this.day,
    required this.initiallyExpanded,
  });

  final TemplateWorkoutDay day;
  final bool initiallyExpanded;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final border = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: theme.colorScheme.outline),
    );

    return ExpansionTile(
      key: PageStorageKey(day.dayNumber),
      initiallyExpanded: initiallyExpanded,
      expansionAnimationStyle: AnimationStyle(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppAnimationDuration.normal,
        curve: AppAnimationCurve.smooth,
        reverseCurve: AppAnimationCurve.standard,
      ),
      backgroundColor: theme.colorScheme.surface,
      collapsedBackgroundColor: theme.colorScheme.surface,
      shape: border,
      collapsedShape: border,
      iconColor: theme.colorScheme.primary,
      collapsedIconColor: theme.colorScheme.primary,
      tilePadding: const EdgeInsets.all(12),
      childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
      leading: _buildDayNumber(context),
      title: Text(
        day.title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        '${day.exercises.length} ${_strings.exercises}',
        style: theme.textTheme.bodySmall,
      ),
      children: [
        const Divider(),
        ListView.builder(
          shrinkWrap: true,
          primary: false,
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsets.zero,
          itemCount: day.exercises.length,
          itemBuilder: (context, index) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: _TemplateExerciseRow(exercise: day.exercises[index]),
          ),
        ),
      ],
    );
  }

  Widget _buildDayNumber(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '${day.dayNumber}',
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// Antrenman içerisindeki hareket satırı

class _TemplateExerciseRow extends StatelessWidget {
  const _TemplateExerciseRow({required this.exercise});

  final TemplateExercise exercise;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.fitness_center_rounded,
          size: 22,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                exercise.exercise.name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${_strings.restTime}: '
                '${exercise.restSeconds} ${_strings.second}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${exercise.setCount} × ${exercise.repetitions}',
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
