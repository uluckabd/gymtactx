import '../../../product/language/app_strings.dart';
import 'exercise.dart';

enum ExerciseDifficulty { beginner, intermediate, advanced }

extension ExerciseDifficultyExtension on ExerciseDifficulty {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case ExerciseDifficulty.beginner:
        return strings.beginner;

      case ExerciseDifficulty.intermediate:
        return strings.intermediate;

      case ExerciseDifficulty.advanced:
        return strings.advanced;
    }
  }
}

enum ExerciseEquipment {
  barbell,
  dumbbell,
  machine,
  cable,
  bodyWeight,
  resistanceBand,
}

extension ExerciseEquipmentExtension on ExerciseEquipment {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case ExerciseEquipment.barbell:
        return strings.barbell;

      case ExerciseEquipment.dumbbell:
        return strings.dumbbell;

      case ExerciseEquipment.machine:
        return strings.machine;

      case ExerciseEquipment.cable:
        return strings.cable;

      case ExerciseEquipment.bodyWeight:
        return strings.bodyWeight;

      case ExerciseEquipment.resistanceBand:
        return strings.resistanceBand;
    }
  }
}

class ExerciseDetail {
  const ExerciseDetail({
    required this.id,
    required this.exercise,
    required this.description,
    required this.difficulty,
    required this.equipment,
    required this.instructions,
    this.secondaryMuscles = const [],
    this.commonMistakes = const [],
    this.alternativeExerciseIds = const [],
    this.imagePath,
    this.animationPath,
    this.videoUrl,
  });

  ExerciseDetail.snapshot(ExerciseDetail source)
    : id = source.id,
      exercise = source.exercise,
      description = source.description,
      difficulty = source.difficulty,
      equipment = source.equipment,
      instructions = List.unmodifiable(source.instructions),
      secondaryMuscles = List.unmodifiable(source.secondaryMuscles),
      commonMistakes = List.unmodifiable(source.commonMistakes),
      alternativeExerciseIds = List.unmodifiable(source.alternativeExerciseIds),
      imagePath = source.imagePath,
      animationPath = source.animationPath,
      videoUrl = source.videoUrl;

  final String id;
  final Exercise exercise;

  final String description;

  final ExerciseDifficulty difficulty;
  final ExerciseEquipment equipment;

  final List<MuscleGroup> secondaryMuscles;

  final List<String> instructions;
  final List<String> commonMistakes;
  final List<String> alternativeExerciseIds;

  final String? imagePath;
  final String? animationPath;
  final String? videoUrl;
}
