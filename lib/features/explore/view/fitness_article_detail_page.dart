import 'package:flutter/material.dart';
import 'package:gymtactx/features/explore/controller/explore_favorites_controller.dart';
import 'package:gymtactx/features/explore/widget/explore_favorite_button.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';

import '../../../product/language/app_strings.dart';
import '../model/fitness_article.dart';
import '../widget/fitness_article_card.dart';

class FitnessArticleDetailPage extends StatelessWidget {
  const FitnessArticleDetailPage({super.key, required this.article});

  final FitnessArticle article;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_strings.articleDetail),
        centerTitle: true,
        actions: [
          ExploreFavoriteButton(
            isFavorite: () => ExploreFavoritesController.instance
                .isArticleFavorite(article.id),
            onTap: () =>
                ExploreFavoritesController.instance.toggleArticle(article.id),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            FadeSlideAnimation(child: _buildArticleImage(context)),
            const SizedBox(height: 20),

            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval,
              child: _buildCategory(context),
            ),
            const SizedBox(height: 10),

            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 2,
              child: _buildTitle(context),
            ),
            const SizedBox(height: 14),

            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 3,
              child: _buildArticleInformation(context),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),

            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 4,
              child: _buildSummary(context),
            ),
            const SizedBox(height: 20),

            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 4,
              child: _buildContent(context),
            ),

            if (article.sources.isNotEmpty) ...[
              const SizedBox(height: 24),
              FadeSlideAnimation(
                delay: AppAnimationDuration.staggerInterval * 4,
                child: _buildSources(context),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildArticleImage(BuildContext context) {
    final String? imagePath = article.imagePath;

    if (imagePath == null || imagePath.isEmpty) {
      return _buildPlaceholder(context);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        imagePath,
        width: double.infinity,
        height: 200,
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

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.18),
            theme.colorScheme.surface,
          ],
        ),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: animationsDisabled ? 1.0 : 0.65, end: 1.0),
        duration: animationsDisabled
            ? Duration.zero
            : AppAnimationDuration.achievement,
        curve: AppAnimationCurve.softBounce,
        builder: (context, scale, child) {
          return Transform.scale(scale: scale, child: child);
        },
        child: Icon(
          getFitnessArticleIcon(article.category),
          size: 72,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildCategory(BuildContext context) {
    final theme = Theme.of(context);

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          article.category.title,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      article.title,
      style: theme.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.bold,
        height: 1.3,
      ),
    );
  }

  Widget _buildArticleInformation(BuildContext context) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        _ArticleInformationItem(
          icon: Icons.schedule_rounded,
          title:
              '${article.readingTimeMinutes} '
              '${_strings.minuteRead}',
        ),
        _ArticleInformationItem(
          icon: Icons.calendar_today_outlined,
          title: _formatDate(article.publishedAt),
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: theme.colorScheme.primary, width: 3),
        ),
      ),
      child: Text(
        article.summary,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.w500,
          color: theme.colorScheme.onSurface,
          height: 1.6,
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      article.content,
      style: theme.textTheme.bodyLarge?.copyWith(
        height: 1.8,
        color: theme.colorScheme.onSurface,
      ),
    );
  }

  Widget _buildSources(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.sources,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: ListView.builder(
            shrinkWrap: true,
            primary: false,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: article.sources.length,
            itemBuilder: (context, index) {
              final source = article.sources[index];

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.link_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: SelectableText(
                        source,
                        style: theme.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');

    final String month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }
}

class _ArticleInformationItem extends StatelessWidget {
  const _ArticleInformationItem({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 6),
        Text(
          title,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
