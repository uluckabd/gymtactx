import '../../program/model/exercise.dart';
import '../data/explore_mock_data.dart';
import '../model/exercise_detail.dart';
import '../model/explore_search_result.dart';
import '../model/fitness_article.dart';
import '../model/workout_template.dart';

class ExploreSearchService {
  const ExploreSearchService();

  static const ExploreMockData _mockData = ExploreMockData();

  static final RegExp _whitespacePattern = RegExp(r'\s+');

  static List<_SearchIndexItem>? _searchIndex;

  List<ExploreSearchResult> search(String query) {
    final normalizedQuery = _normalize(query);

    if (normalizedQuery.isEmpty) {
      return [];
    }

    final words = normalizedQuery.split(' ').toSet();

    final index = _searchIndex ??= _buildSearchIndex();

    return [
      for (final item in index)
        if (words.every(item.normalizedText.contains)) item.result,
    ];
  }

  static List<_SearchIndexItem> _buildSearchIndex() {
    return [
      ..._buildExerciseIndex(),
      ..._buildProgramIndex(),
      ..._buildArticleIndex(),
    ];
  }

  // Hareket indeksi

  static Iterable<_SearchIndexItem> _buildExerciseIndex() {
    return _mockData.getExerciseDetails().map((detail) {
      final searchableText = [
        detail.exercise.name,
        detail.exercise.muscleGroup?.title ?? '',
        detail.description,
        detail.equipment.title,
        detail.difficulty.title,
        ...detail.secondaryMuscles.map((muscle) => muscle.title),
      ].join(' ');

      return _SearchIndexItem(
        normalizedText: _normalize(searchableText),
        result: ExploreSearchResult.exercise(detail),
      );
    });
  }

  // Program indeksi

  static Iterable<_SearchIndexItem> _buildProgramIndex() {
    return _mockData.getWorkoutTemplates().map((program) {
      final searchableText = [
        program.title,
        program.description,
        program.difficulty.title,
        program.goal.title,
      ].join(' ');

      return _SearchIndexItem(
        normalizedText: _normalize(searchableText),
        result: ExploreSearchResult.program(program),
      );
    });
  }

  // Makale indeksi

  static Iterable<_SearchIndexItem> _buildArticleIndex() {
    return _mockData.getFitnessArticles().map((article) {
      final searchableText = [
        article.title,
        article.summary,
        article.category.title,
        article.content,
      ].join(' ');

      return _SearchIndexItem(
        normalizedText: _normalize(searchableText),
        result: ExploreSearchResult.article(article),
      );
    });
  }

  // Arama indeksini yenileme

  void invalidateIndex() {
    _searchIndex = null;
  }

  // Türkçe karakter desteği

  static String _normalize(String value) {
    return value
        .replaceAll('İ', 'i')
        .replaceAll('I', 'ı')
        .toLowerCase()
        .replaceAll('ı', 'i')
        .replaceAll('ğ', 'g')
        .replaceAll('ü', 'u')
        .replaceAll('ş', 's')
        .replaceAll('ö', 'o')
        .replaceAll('ç', 'c')
        .replaceAll(_whitespacePattern, ' ')
        .trim();
  }
}

class _SearchIndexItem {
  const _SearchIndexItem({required this.normalizedText, required this.result});

  final String normalizedText;
  final ExploreSearchResult result;
}
