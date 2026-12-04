import 'package:flutter/material.dart';
import 'package:gymtactx/features/explore/controller/explore_favorites_controller.dart';
import 'package:gymtactx/features/explore/widget/explore_favorite_button.dart';

import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_page_transition.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import '../data/explore_mock_data.dart';
import '../model/exercise_detail.dart';
import '../widget/exercise_library_card.dart';

class ExerciseDetailPage extends StatelessWidget {
  const ExerciseDetailPage({super.key, required this.detail});

  final ExerciseDetail detail;

  final AppStrings _strings = const AppStrings();

  final ExploreMockData _mockData = const ExploreMockData();

  final double _pagePadding = 16;
  final double _sectionSpacing = 24;

  @override
  Widget build(BuildContext context) {
    final List<ExerciseDetail> alternatives = _mockData.getAlternativeExercises(
      detail,
    );

    return Scaffold(
      appBar: _buildAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(_pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeSlideAnimation(
                delay: AppAnimationDuration.staggerInterval * 0,
                child: _buildExerciseMedia(context),
              ),
              const SizedBox(height: 20),
              FadeSlideAnimation(
                delay: AppAnimationDuration.staggerInterval * 1,
                child: _buildExerciseHeader(context),
              ),
              const SizedBox(height: 12),
              FadeSlideAnimation(
                delay: AppAnimationDuration.staggerInterval * 2,
                child: _buildExerciseTags(context),
              ),
              const SizedBox(height: 16),
              FadeSlideAnimation(
                delay: AppAnimationDuration.staggerInterval * 3,
                child: _buildDescription(context),
              ),
              SizedBox(height: _sectionSpacing),
              if (detail.exercise.muscleGroup != null ||
                  detail.secondaryMuscles.isNotEmpty) ...[
                FadeSlideAnimation(
                  delay: AppAnimationDuration.staggerInterval * 4,
                  child: _buildMuscleSection(context),
                ),
                SizedBox(height: _sectionSpacing),
              ],
              if (detail.instructions.isNotEmpty) ...[
                FadeSlideAnimation(
                  delay: AppAnimationDuration.staggerInterval * 4,
                  child: _buildInstructionsSection(context),
                ),
                SizedBox(height: _sectionSpacing),
              ],
              if (detail.commonMistakes.isNotEmpty) ...[
                FadeSlideAnimation(
                  delay: AppAnimationDuration.staggerInterval * 4,
                  child: _buildMistakesSection(context),
                ),
                SizedBox(height: _sectionSpacing),
              ],
              if (alternatives.isNotEmpty)
                FadeSlideAnimation(
                  delay: AppAnimationDuration.staggerInterval * 4,
                  child: _buildAlternativesSection(context, alternatives),
                ),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    final controller = ExploreFavoritesController.instance;

    return AppBar(
      title: Text(_strings.exerciseDetail),
      centerTitle: true,
      actions: [
        ExploreFavoriteButton(
          isFavorite: () => controller.isExerciseFavorite(detail.id),
          onTap: () => controller.toggleExercise(detail.id),
        ),
      ],
    );
  }

  // Hareket görseli ve animasyonu

  Widget _buildExerciseMedia(BuildContext context) {
    final String? mediaPath = detail.animationPath ?? detail.imagePath;

    if (mediaPath == null || mediaPath.isEmpty) {
      return _buildMediaPlaceholder(context);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Image.asset(
          mediaPath,
          fit: BoxFit.contain,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded ||
                MediaQuery.disableAnimationsOf(context)) {
              return child;
            }
            return AnimatedOpacity(
              opacity: frame == null ? 0.0 : 1.0,
              duration: AppAnimationDuration.cardEntrance,
              curve: AppAnimationCurve.entrance,
              child: child,
            );
          },
          errorBuilder: (context, error, stackTrace) {
            return _buildMediaPlaceholder(context);
          },
        ),
      ),
    );
  }

  Widget _buildMediaPlaceholder(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.15),
            theme.colorScheme.surface,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.75, end: 1.0),
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppAnimationDuration.slow,
            curve: AppAnimationCurve.softBounce,
            builder: (context, scale, child) => Transform.scale(
              scale: scale,
              child: child,
            ),
            child: Icon(
              Icons.fitness_center_rounded,
              size: 64,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              _strings.exerciseMediaUnavailable,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Hareket başlığı

  Widget _buildExerciseHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      detail.exercise.name,
      style: theme.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.bold,
      ),
    );
  }

  // Hareket etiketleri

  Widget _buildExerciseTags(BuildContext context) {
    final MuscleGroup? muscleGroup = detail.exercise.muscleGroup;

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        if (muscleGroup != null)
          _ExerciseTag(
            icon: Icons.accessibility_new_rounded,
            title: muscleGroup.title,
          ),
        _ExerciseTag(
          icon: Icons.fitness_center_rounded,
          title: detail.equipment.title,
        ),
        _ExerciseTag(
          icon: Icons.bar_chart_rounded,
          title: detail.difficulty.title,
        ),
      ],
    );
  }

  Widget _buildDescription(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      detail.description,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        height: 1.6,
      ),
    );
  }

  // Çalışan kas grupları

  Widget _buildMuscleSection(BuildContext context) {
    final MuscleGroup? primaryMuscle = detail.exercise.muscleGroup;

    return _ExerciseDetailSection(
      title: _strings.workingMuscles,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (primaryMuscle != null)
            _buildMuscleGroup(
              context,
              title: _strings.primaryMuscles,
              muscles: [primaryMuscle],
              isPrimary: true,
            ),
          if (primaryMuscle != null && detail.secondaryMuscles.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 12),
          ],
          if (detail.secondaryMuscles.isNotEmpty)
            _buildMuscleGroup(
              context,
              title: _strings.secondaryMuscles,
              muscles: detail.secondaryMuscles,
              isPrimary: false,
            ),
        ],
      ),
    );
  }

  Widget _buildMuscleGroup(
    BuildContext context, {
    required String title,
    required List<MuscleGroup> muscles,
    required bool isPrimary,
  }) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: muscles.map((muscle) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isPrimary
                    ? theme.colorScheme.primary.withValues(alpha: 0.12)
                    : theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isPrimary
                      ? theme.colorScheme.primary.withValues(alpha: 0.35)
                      : theme.colorScheme.outline,
                ),
              ),
              child: Text(
                muscle.title,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: isPrimary
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  // Hareketin uygulanışı

  Widget _buildInstructionsSection(BuildContext context) {
    return _ExerciseDetailSection(
      title: _strings.exerciseInstructions,
      child: ListView.separated(
        shrinkWrap: true,
        primary: false,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: detail.instructions.length,
        separatorBuilder: (context, index) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          return FadeSlideAnimation(
            delay: AppAnimationDuration.staggerInterval * (index > 4 ? 4 : index),
            beginOffset: const Offset(0.04, 0),
            child: _InstructionRow(
              step: index + 1,
              instruction: detail.instructions[index],
            ),
          );
        },
      ),
    );
  }

  // Sık yapılan hatalar

  Widget _buildMistakesSection(BuildContext context) {
    final theme = Theme.of(context);

    return _ExerciseDetailSection(
      title: _strings.commonMistakes,
      child: ListView.separated(
        shrinkWrap: true,
        primary: false,
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: detail.commonMistakes.length,
        separatorBuilder: (context, index) => const SizedBox(height: 14),
        itemBuilder: (context, index) {
          return FadeSlideAnimation(
            delay: AppAnimationDuration.staggerInterval * (index > 4 ? 4 : index),
            beginOffset: const Offset(0.04, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: theme.colorScheme.error,
                  size: 22,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    detail.commonMistakes[index],
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // Alternatif hareketler

  Widget _buildAlternativesSection(
    BuildContext context,
    List<ExerciseDetail> alternatives,
  ) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.alternativeExercises,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          primary: false,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: alternatives.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final alternative = alternatives[index];
            return FadeSlideAnimation(
              key: ValueKey(alternative.id),
              delay: AppAnimationDuration.staggerInterval * (index > 4 ? 4 : index),
              child: ScaleTapAnimation(
                pressedScale: 0.97,
                child: ExerciseLibraryCard(
                  detail: alternative,
                  onTap: () => _openAlternative(context, alternative),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  void _openAlternative(BuildContext context, ExerciseDetail alternative) {
    Navigator.of(context).pushReplacement(
      AppPageTransition<void>(
        page: ExerciseDetailPage(detail: alternative),
      ),
    );
  }
}

// Ortak detay bölümü

class _ExerciseDetailSection extends StatelessWidget {
  const _ExerciseDetailSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: child,
        ),
      ],
    );
  }
}

// Hareket bilgi etiketi

class _ExerciseTag extends StatelessWidget {
  const _ExerciseTag({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            title,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// Numaralı uygulama adımı

class _InstructionRow extends StatelessWidget {
  const _InstructionRow({required this.step, required this.instruction});

  final int step;
  final String instruction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colorScheme.primary.withValues(alpha: 0.12),
          ),
          child: Text(
            '$step',
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              instruction,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
