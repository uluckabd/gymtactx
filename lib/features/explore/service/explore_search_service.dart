import '../../program/model/exercise.dart';
import '../data/explore_mock_data.dart';
import '../model/exercise_detail.dart';
import '../model/explore_search_result.dart';
import '../model/fitness_article.dart';
import '../model/workout_template.dart';

class ExploreSearchService {
  const ExploreSearchService();

  final ExploreMockData _mockData = const ExploreMockData();

  List<ExploreSearchResult> search(String query) {
    final String normalizedQuery = _normalize(query);

    if (normalizedQuery.isEmpty) {
      return [];
    }

    return [
      ..._searchExercises(normalizedQuery),
      ..._searchPrograms(normalizedQuery),
      ..._searchArticles(normalizedQuery),
    ];
  }

  // Hareket arama

  List<ExploreSearchResult> _searchExercises(String query) {
    return _mockData
        .getExerciseDetails()
        .where((detail) {
          final String searchableText = [
            detail.exercise.name,
            detail.exercise.muscleGroup?.title ?? '',
            detail.description,
            detail.equipment.title,
            detail.difficulty.title,
            ...detail.secondaryMuscles.map((muscle) => muscle.title),
          ].join(' ');

          return _matches(searchableText, query);
        })
        .map(ExploreSearchResult.exercise)
        .toList();
  }

  // Program arama

  List<ExploreSearchResult> _searchPrograms(String query) {
    return _mockData
        .getWorkoutTemplates()
        .where((program) {
          final String searchableText = [
            program.title,
            program.description,
            program.difficulty.title,
            program.goal.title,
          ].join(' ');

          return _matches(searchableText, query);
        })
        .map(ExploreSearchResult.program)
        .toList();
  }

  // Makale arama

  List<ExploreSearchResult> _searchArticles(String query) {
    return _mockData
        .getFitnessArticles()
        .where((article) {
          final String searchableText = [
            article.title,
            article.summary,
            article.category.title,
            article.content,
          ].join(' ');

          return _matches(searchableText, query);
        })
        .map(ExploreSearchResult.article)
        .toList();
  }

  bool _matches(String text, String query) {
    final String normalizedText = _normalize(text);

    final List<String> words = query.split(' ');

    return words.every((word) => normalizedText.contains(word));
  }

  // Türkçe karakter desteği

  String _normalize(String value) {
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
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
