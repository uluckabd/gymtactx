import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';
import '../model/fitness_article.dart';
import 'fitness_article_card.dart';

class FitnessGuideCard extends StatelessWidget {
  const FitnessGuideCard({
    super.key,
    required this.articles,
    required this.onArticleSelected,
    required this.onSeeAllTap,
  });

  final List<FitnessArticle> articles;
  final ValueChanged<FitnessArticle> onArticleSelected;
  final VoidCallback onSeeAllTap;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        const SizedBox(height: 12),
        _buildArticleList(),
      ],
    );
  }

  Widget _buildArticleList() {
    final displayedArticles = articles.take(3).toList();

    return ListView.separated(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: displayedArticles.length,
      separatorBuilder: (context, index) {
        return const SizedBox(height: 10);
      },
      itemBuilder: (context, index) {
        final article = displayedArticles[index];

        return FadeSlideAnimation(
          key: ValueKey(article.id),
          delay: AppAnimationDuration.staggerInterval * index,
          child: ScaleTapAnimation(
            pressedScale: 0.97,
            child: FitnessArticleCard(
              article: article,
              onTap: () => onArticleSelected(article),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.fitnessGuide,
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
}
