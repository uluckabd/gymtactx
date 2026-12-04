import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../model/workout_template.dart';
import 'workout_template_card.dart';

class PopularProgramsCard extends StatelessWidget {
  const PopularProgramsCard({
    super.key,
    required this.programs,
    required this.onProgramSelected,
    required this.onSeeAllTap,
  });

  final List<WorkoutTemplate> programs;

  final ValueChanged<WorkoutTemplate> onProgramSelected;
  final VoidCallback onSeeAllTap;

  final AppStrings _strings = const AppStrings();

  final double _cardWidth = 200;
  final double _cardHeight = 290;

  @override
  Widget build(BuildContext context) {
    if (programs.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        const SizedBox(height: 12),
        _buildProgramsList(),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.popularPrograms,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ScaleTapAnimation(
          pressedScale: 0.94,
          child: TextButton(
            onPressed: onSeeAllTap,
            child: Text(_strings.seeAll),
          ),
        ),
      ],
    );
  }

  Widget _buildProgramsList() {
    return SizedBox(
      height: _cardHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: programs.length,
        separatorBuilder: (context, index) {
          return const SizedBox(width: 12);
        },
        itemBuilder: (context, index) {
          final WorkoutTemplate program = programs[index];

          return SizedBox(
            width: _cardWidth,
            child: FadeSlideAnimation(
              delay:
                  AppAnimationDuration.staggerInterval *
                  (index > 4 ? 4 : index),
              beginOffset: const Offset(0.12, 0),
              child: ScaleTapAnimation(
                pressedScale: 0.97,
                child: WorkoutTemplateCard(
                  program: program,
                  onTap: () => onProgramSelected(program),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
