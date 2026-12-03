import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';
import '../../../product/animation/fade_slide_animation.dart';

import '../../../product/language/app_strings.dart';
import '../controller/gym_feedback_controller.dart';
import '../model/gym_feedback.dart';
import 'gym_feedback_item.dart';

class GymFeedbackCard extends StatelessWidget {
  const GymFeedbackCard({
    super.key,
    required this.gymId,
    required this.memberId,
    required this.onCategorySelected,
    required this.onHistoryTap,
  });

  final String? gymId;
  final String? memberId;

  final ValueChanged<GymFeedbackCategory> onCategorySelected;

  final VoidCallback onHistoryTap;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final controller = GymFeedbackController.instance;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, child) {
          final GymFeedback? latestFeedback = controller.getLatestFeedback(
            gymId: gymId,
            memberId: memberId,
          );

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 20),
              _buildCategoryGrid(),
              const SizedBox(height: 16),
              const Divider(),
              const SizedBox(height: 8),
              _buildHistoryHeader(context),
              const SizedBox(height: 12),

              AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppAnimationDuration.notification,
                switchInCurve: AppAnimationCurve.entrance,
                switchOutCurve: AppAnimationCurve.exit,
                child: latestFeedback != null
                    ? GymFeedbackItem(
                        key: ObjectKey(latestFeedback),
                        feedback: latestFeedback,
                      )
                    : KeyedSubtree(
                        key: const ValueKey('empty_feedback'),
                        child: _buildEmptyState(context),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.feedback_outlined,
              color: theme.colorScheme.primary,
              size: 28,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _strings.improveYourGym,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          _strings.improveYourGymDescription,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // Bildirim kategorileri

  Widget _buildCategoryGrid() {
    return GridView.builder(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        mainAxisExtent: 105,
      ),
      itemCount: GymFeedbackCategory.values.length,
      itemBuilder: (context, index) {
        final GymFeedbackCategory category = GymFeedbackCategory.values[index];

        return FadeSlideAnimation(
          key: ValueKey(category),
          delay: AppAnimationDuration.staggerInterval * index,
          child: ScaleTapAnimation(
            pressedScale: 0.95,
            child: _FeedbackCategoryCard(
              category: category,
              onTap: () => onCategorySelected(category),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHistoryHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.lastFeedback,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ScaleTapAnimation(
          child: TextButton(
            onPressed: onHistoryTap,
            child: Text(_strings.seeAll),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.inbox_outlined,
              color: theme.colorScheme.primary,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              _strings.noFeedback,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Bildirim kategorisi kartı

class _FeedbackCategoryCard extends StatelessWidget {
  const _FeedbackCategoryCard({required this.category, required this.onTap});

  final GymFeedbackCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderRadius = BorderRadius.circular(12);

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.scaffoldBackgroundColor,
            borderRadius: borderRadius,
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(_categoryIcon, size: 26, color: theme.colorScheme.primary),
              const Spacer(),
              Text(
                category.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData get _categoryIcon {
    switch (category) {
      case GymFeedbackCategory.brokenEquipment:
        return Icons.build_outlined;

      case GymFeedbackCategory.cleaning:
        return Icons.cleaning_services_outlined;

      case GymFeedbackCategory.ventilation:
        return Icons.air_rounded;

      case GymFeedbackCategory.security:
        return Icons.security_rounded;

      case GymFeedbackCategory.equipmentRequest:
        return Icons.fitness_center_rounded;

      case GymFeedbackCategory.other:
        return Icons.chat_bubble_outline_rounded;
    }
  }
}
