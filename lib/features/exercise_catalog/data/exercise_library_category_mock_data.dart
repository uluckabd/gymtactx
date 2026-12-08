import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise_library_category.dart';

class ExerciseLibraryCategoryMockData {
  ExerciseLibraryCategoryMockData._();

  static List<ExerciseLibraryCategory> getCategories() {
    return [
      _muscle('chest', MuscleGroup.chest, 'dumbbell'),
      _muscle('back', MuscleGroup.back, 'person-standing'),
      _muscle('shoulder', MuscleGroup.shoulder, 'accessibility'),
      _muscle('biceps', MuscleGroup.biceps, 'biceps-flexed'),
      _muscle('triceps', MuscleGroup.triceps, 'dumbbell'),
      _muscle('forearm', MuscleGroup.forearm, 'hand'),
      _muscle('leg', MuscleGroup.leg, 'footprints'),

      _category('core', ExerciseCategory.core, 'activity'),
      _category('cardio', ExerciseCategory.cardio, 'heart-pulse'),
      _category('explosive_power', ExerciseCategory.explosivePower, 'zap'),
      _category('mobility', ExerciseCategory.mobility, 'move'),
    ];
  }

  static ExerciseLibraryCategory _muscle(
    String id,
    MuscleGroup group,
    String iconKey,
  ) {
    return ExerciseLibraryCategory(
      id: id,
      title: group.title,
      iconKey: iconKey,
      exerciseCategory: ExerciseCategory.strength,
      muscleGroup: group,
    );
  }

  static ExerciseLibraryCategory _category(
    String id,
    ExerciseCategory category,
    String iconKey,
  ) {
    return ExerciseLibraryCategory(
      id: id,
      title: category.title,
      iconKey: iconKey,
      exerciseCategory: category,
    );
  }
}
