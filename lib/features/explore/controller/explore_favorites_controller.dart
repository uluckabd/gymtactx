import '../../exercise_catalog/data/exercise_catalog.dart';
import 'package:flutter/foundation.dart';

import '../data/explore_mock_data.dart';
import '../model/exercise_detail.dart';
import '../model/fitness_article.dart';
import '../model/workout_template.dart';

class ExploreFavoritesController extends ChangeNotifier {
  ExploreFavoritesController({ExerciseCatalog? catalog})
    : _catalog = catalog ?? ExerciseCatalog.shared {
    _catalog.addListener(_catalogChanged);
  }

  final ExerciseCatalog _catalog;

  void _catalogChanged() {
    _exerciseCache = null;
    if (_exerciseIds.isNotEmpty) notifyListeners();
  }

  @override
  void dispose() {
    _catalog.removeListener(_catalogChanged);
    super.dispose();
  }

  static final ExploreFavoritesController instance =
      ExploreFavoritesController();

  final ExploreMockData _mockData = const ExploreMockData();

  final Set<String> _exerciseIds = {};
  final Set<String> _programIds = {};
  final Set<String> _articleIds = {};

  // Favori önbellekleri

  List<ExerciseDetail>? _exerciseCache;
  List<WorkoutTemplate>? _programCache;
  List<FitnessArticle>? _articleCache;

  // Favori hareketler

  List<ExerciseDetail> get favoriteExercises {
    return _exerciseCache ??= _exerciseIds.isEmpty
        ? const <ExerciseDetail>[]
        : List<ExerciseDetail>.unmodifiable(
            _catalog.details.where(
              (exercise) => _exerciseIds.contains(exercise.id),
            ),
          );
  }

  // Favori programlar

  List<WorkoutTemplate> get favoritePrograms {
    return _programCache ??= _programIds.isEmpty
        ? const <WorkoutTemplate>[]
        : List<WorkoutTemplate>.unmodifiable(
            _mockData.getWorkoutTemplates().where(
              (program) => _programIds.contains(program.id),
            ),
          );
  }

  // Favori makaleler

  List<FitnessArticle> get favoriteArticles {
    return _articleCache ??= _articleIds.isEmpty
        ? const <FitnessArticle>[]
        : List<FitnessArticle>.unmodifiable(
            _mockData.getFitnessArticles().where(
              (article) => _articleIds.contains(article.id),
            ),
          );
  }

  // Favori sayıları

  int get exerciseCount => favoriteExercises.length;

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

    _exerciseCache = null;

    notifyListeners();
  }

  // Program ekleme ve çıkarma

  void toggleProgram(String id) {
    _toggleFavorite(_programIds, id);

    _programCache = null;

    notifyListeners();
  }

  // Makale ekleme ve çıkarma

  void toggleArticle(String id) {
    _toggleFavorite(_articleIds, id);

    _articleCache = null;

    notifyListeners();
  }

  void _toggleFavorite(Set<String> ids, String id) {
    if (!ids.remove(id)) {
      ids.add(id);
    }
  }

  // Tüm önbellekleri temizleme

  void _clearCache() {
    _exerciseCache = null;
    _programCache = null;
    _articleCache = null;
  }

  // Oturum kapatıldığında kullanılacak

  void clearFavorites() {
    final bool hadFavorites = totalCount > 0;

    _exerciseIds.clear();
    _programIds.clear();
    _articleIds.clear();

    _clearCache();

    if (hadFavorites) {
      notifyListeners();
    }
  }
}
