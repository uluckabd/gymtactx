import 'package:flutter/material.dart';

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
        ...articles
            .take(3)
            .map(
              (article) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FitnessArticleCard(
                  article: article,
                  onTap: () => onArticleSelected(article),
                ),
              ),
            ),
      ],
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
        TextButton(onPressed: onSeeAllTap, child: Text(_strings.seeAll)),
      ],
    );
  }
}
