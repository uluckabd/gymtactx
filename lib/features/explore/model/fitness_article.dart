import '../../../product/language/app_strings.dart';

enum FitnessArticleCategory { training, nutrition, recovery, equipment }

extension FitnessArticleCategoryExtension on FitnessArticleCategory {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case FitnessArticleCategory.training:
        return strings.trainingTechniques;

      case FitnessArticleCategory.nutrition:
        return strings.nutrition;

      case FitnessArticleCategory.recovery:
        return strings.recovery;

      case FitnessArticleCategory.equipment:
        return strings.equipment;
    }
  }
}

class FitnessArticle {
  const FitnessArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.category,
    required this.readingTimeMinutes,
    required this.publishedAt,
    this.imagePath,
    this.sources = const [],
  });

  final String id;

  final String title;
  final String summary;
  final String content;

  final FitnessArticleCategory category;

  final int readingTimeMinutes;
  final DateTime publishedAt;

  final String? imagePath;
  final List<String> sources;
}
