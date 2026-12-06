import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';

class ExploreCategories extends StatelessWidget {
  const ExploreCategories({
    super.key,
    required this.onExercisesTap,
    required this.onProgramsTap,
    required this.onFitnessGuideTap,
    required this.onCalculatorsTap,
  });

  final VoidCallback onExercisesTap;
  final VoidCallback onProgramsTap;
  final VoidCallback onFitnessGuideTap;
  final VoidCallback onCalculatorsTap;

  final AppStrings _strings = const AppStrings();

  final double _itemSpacing = 12;
  final double _cardHeight = 140;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.categories,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        _buildCategoryGrid(),
      ],
    );
  }

  Widget _buildCategoryGrid() {
    final List<Widget> cards = [
      _ExploreCategoryCard(
        icon: Icons.fitness_center_rounded,
        title: _strings.exercises,
        description: _strings.exerciseLibrary,
        onTap: onExercisesTap,
      ),
      _ExploreCategoryCard(
        icon: Icons.assignment_outlined,
        title: _strings.readyPrograms,
        description: _strings.popularPrograms,
        onTap: onProgramsTap,
      ),
      _ExploreCategoryCard(
        icon: Icons.menu_book_rounded,
        title: _strings.fitnessGuide,
        description: _strings.fitnessGuideDescription,
        onTap: onFitnessGuideTap,
      ),
      _ExploreCategoryCard(
        icon: Icons.calculate_outlined,
        title: _strings.calculators,
        description: _strings.fitnessTools,
        onTap: onCalculatorsTap,
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: _itemSpacing,
        mainAxisSpacing: _itemSpacing,
        mainAxisExtent: _cardHeight,
      ),
      itemCount: cards.length,
      itemBuilder: (context, index) {
        return FadeSlideAnimation(
          delay: AppAnimationDuration.staggerInterval * index,
          child: ScaleTapAnimation(pressedScale: 0.95, child: cards[index]),
        );
      },
    );
  }
}

class _ExploreCategoryCard extends StatelessWidget {
  const _ExploreCategoryCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final borderRadius = BorderRadius.circular(16);

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: borderRadius,
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildIconRow(context),
              const Spacer(),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIconRow(BuildContext context) {
    final theme = Theme.of(context);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: areAnimationsDisabled ? 1.0 : 0.70,
              end: 1.0,
            ),
            duration: areAnimationsDisabled
                ? Duration.zero
                : AppAnimationDuration.slow,
            curve: AppAnimationCurve.softBounce,
            builder: (context, scale, child) {
              return Transform.scale(scale: scale, child: child);
            },
            child: Icon(icon, color: theme.colorScheme.primary, size: 24),
          ),
        ),
        const Spacer(),
        Icon(
          Icons.arrow_outward_rounded,
          size: 16,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ],
    );
  }
}
