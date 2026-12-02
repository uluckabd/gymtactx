import 'package:flutter/foundation.dart';

import '../data/explore_mock_data.dart';
import '../model/exercise_detail.dart';
import '../model/fitness_article.dart';
import '../model/workout_template.dart';

class ExploreFavoritesController extends ChangeNotifier {
  ExploreFavoritesController._();

  static final ExploreFavoritesController instance =
      ExploreFavoritesController._();

  final ExploreMockData _mockData = const ExploreMockData();

  final Set<String> _exerciseIds = {};
  final Set<String> _programIds = {};
  final Set<String> _articleIds = {};

  // Favori hareketler

  List<ExerciseDetail> get favoriteExercises {
    return _mockData
        .getExerciseDetails()
        .where((exercise) => _exerciseIds.contains(exercise.id))
        .toList();
  }

  // Favori programlar

  List<WorkoutTemplate> get favoritePrograms {
    return _mockData
        .getWorkoutTemplates()
        .where((program) => _programIds.contains(program.id))
        .toList();
  }

  // Favori makaleler

  List<FitnessArticle> get favoriteArticles {
    return _mockData
        .getFitnessArticles()
        .where((article) => _articleIds.contains(article.id))
        .toList();
  }

  // Favori sayıları

  int get exerciseCount => _exerciseIds.length;

  int get programCount => _programIds.length;

  int get articleCount => _articleIds.length;

  int get totalCount => exerciseCount + programCount + articleCount;

  // Favori kontrolü

  bool isExerciseFavorite(String id) {
    return _exerciseIds.contains(id);
  }

  bool isProgramFavorite(String id) {
    return _programIds.contains(id);
  }

  bool isArticleFavorite(String id) {
    return _articleIds.contains(id);
  }

  // Hareket ekleme ve çıkarma

  void toggleExercise(String id) {
    _toggleFavorite(_exerciseIds, id);
  }

  // Program ekleme ve çıkarma

  void toggleProgram(String id) {
    _toggleFavorite(_programIds, id);
  }

  // Makale ekleme ve çıkarma

  void toggleArticle(String id) {
    _toggleFavorite(_articleIds, id);
  }

  void _toggleFavorite(Set<String> ids, String id) {
    if (ids.contains(id)) {
      ids.remove(id);
    } else {
      ids.add(id);
    }

    notifyListeners();
  }

  // Oturum kapatıldığında kullanılacak

  void clearFavorites() {
    _exerciseIds.clear();
    _programIds.clear();
    _articleIds.clear();

    notifyListeners();
  }
}
