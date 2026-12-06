import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/product/search/search_normalization.dart';
import '../../program/model/exercise.dart';
import '../data/explore_mock_data.dart';
import '../model/exercise_detail.dart';
import '../model/explore_search_result.dart';
import '../model/fitness_article.dart';
import '../model/workout_template.dart';

class ExploreSearchService {
  const ExploreSearchService({this.catalog});

  final ExerciseCatalog? catalog;

  static const ExploreMockData _mockData = ExploreMockData();

  static List<_SearchIndexItem>? _searchIndex;
  static List<ExerciseDetail>? _indexedExercises;

  List<ExploreSearchResult> search(String query) {
    final normalizedQuery = normalizeIndexedSearch(query);

    if (normalizedQuery.isEmpty) {
      return [];
    }

    final words = normalizedQuery.split(' ').toSet();

    final exercises = (catalog ?? ExerciseCatalog.shared).details;
    if (!identical(_indexedExercises, exercises)) {
      _searchIndex = null;
      _indexedExercises = exercises;
    }
    final index = _searchIndex ??= _buildSearchIndex(exercises);

    return [
      for (final item in index)
        if (words.every(item.normalizedText.contains)) item.result,
    ];
  }

  static List<_SearchIndexItem> _buildSearchIndex(List<ExerciseDetail> exercises) {
    return [
      ..._buildExerciseIndex(exercises),
      ..._buildProgramIndex(),
      ..._buildArticleIndex(),
    ];
  }

  // Hareket indeksi

  static Iterable<_SearchIndexItem> _buildExerciseIndex(List<ExerciseDetail> exercises) {
    return exercises.map((detail) {
      final searchableText = [
        detail.exercise.name,
        detail.exercise.muscleGroup?.title ?? '',
        detail.description,
        detail.equipment.title,
        detail.difficulty.title,
        ...detail.secondaryMuscles.map((muscle) => muscle.title),
      ].join(' ');

      return _SearchIndexItem(
        normalizedText: normalizeIndexedSearch(searchableText),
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
        normalizedText: normalizeIndexedSearch(searchableText),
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
        normalizedText: normalizeIndexedSearch(searchableText),
        result: ExploreSearchResult.article(article),
      );
    });
  }

  // Arama indeksini yenileme

  void invalidateIndex() {
    _searchIndex = null;
  }

  // Türkçe karakter desteği
}

class _SearchIndexItem {
  const _SearchIndexItem({required this.normalizedText, required this.result});

  final String normalizedText;
  final ExploreSearchResult result;
}
