import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';

class ExerciseLibraryCategory {
  ExerciseLibraryCategory({
    required this.id,
    required this.title,
    required this.iconKey,
    this.exerciseCategory,
    this.muscleGroup,
    Iterable<String> exerciseIds = const [],
  }) : exerciseIds = Set.unmodifiable(exerciseIds);

  final String id;
  final String title;
  final String iconKey;

  final ExerciseCategory? exerciseCategory;
  final MuscleGroup? muscleGroup;
  final Set<String> exerciseIds;

  bool matches(Exercise exercise) {
    if (exerciseIds.contains(exercise.id)) {
      return true;
    }

    if (exerciseCategory == null) return false;

    return exercise.category == exerciseCategory &&
        (muscleGroup == null || exercise.muscleGroup == muscleGroup);
  }

  ExerciseLibraryCategory copyWith({
    String? title,
    String? iconKey,
    Iterable<String>? exerciseIds,
  }) {
    return ExerciseLibraryCategory(
      id: id,
      title: title ?? this.title,
      iconKey: iconKey ?? this.iconKey,
      exerciseCategory: exerciseCategory,
      muscleGroup: muscleGroup,
      exerciseIds: exerciseIds ?? this.exerciseIds,
    );
  }
}
