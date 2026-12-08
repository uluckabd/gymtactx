import 'package:flutter/foundation.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_library_category_mock_data.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise_library_category.dart';

class ExerciseLibraryCategoryRepository extends ChangeNotifier {
  ExerciseLibraryCategoryRepository({
    Iterable<ExerciseLibraryCategory>? initialCategories,
  }) : _categories = List.unmodifiable(
         initialCategories ?? ExerciseLibraryCategoryMockData.getCategories(),
       );

  List<ExerciseLibraryCategory> _categories;

  List<ExerciseLibraryCategory> get categories => _categories;

  bool addCategory(ExerciseLibraryCategory category) {
    if (!_isValid(category)) return false;

    if (_categories.any((item) => item.id == category.id)) {
      return false;
    }

    _categories = List.unmodifiable([..._categories, category]);

    notifyListeners();

    return true;
  }

  bool updateCategory(ExerciseLibraryCategory category) {
    if (!_isValid(category)) return false;

    final index = _categories.indexWhere((item) => item.id == category.id);

    if (index == -1) return false;

    final updatedCategories = [..._categories];

    updatedCategories[index] = category;

    _categories = List.unmodifiable(updatedCategories);

    notifyListeners();

    return true;
  }

  bool removeCategory(String id) {
    if (!_categories.any((item) => item.id == id)) {
      return false;
    }

    _categories = List.unmodifiable(_categories.where((item) => item.id != id));

    notifyListeners();

    return true;
  }

  bool _isValid(ExerciseLibraryCategory category) {
    return category.id.trim().isNotEmpty && category.title.trim().isNotEmpty;
  }
}
