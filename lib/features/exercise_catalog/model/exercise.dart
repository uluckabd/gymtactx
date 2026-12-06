import 'exercise_ids.dart';

import '../../../product/language/app_strings.dart';

enum ExerciseCategory { strength, cardio, core, explosivePower, mobility }

enum MuscleGroup { chest, back, shoulder, biceps, triceps, forearm, leg }

enum ExerciseDurationUnit { second, minute }

class Exercise {
  const Exercise({
    required this.name,
    String? id,
    required this.category,
    this.muscleGroup,
    this.setCount,
    this.repetitionCount,
    this.duration,
    this.durationUnit,
  }) : _id = id;

  final String? _id;
  String get id => _id ?? exerciseIdForName(name);

  final String name;
  final ExerciseCategory category;
  final MuscleGroup? muscleGroup;

  final int? setCount;
  final int? repetitionCount;
  final int? duration;
  final ExerciseDurationUnit? durationUnit;
}

extension ExerciseCategoryExtension on ExerciseCategory {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case ExerciseCategory.strength:
        return strings.strength;
      case ExerciseCategory.cardio:
        return strings.cardio;
      case ExerciseCategory.core:
        return strings.core;
      case ExerciseCategory.explosivePower:
        return strings.explosivePower;
      case ExerciseCategory.mobility:
        return strings.mobility;
    }
  }
}

extension MuscleGroupExtension on MuscleGroup {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case MuscleGroup.chest:
        return strings.chest;
      case MuscleGroup.back:
        return strings.back;
      case MuscleGroup.shoulder:
        return strings.shoulder;
      case MuscleGroup.biceps:
        return strings.biceps;
      case MuscleGroup.triceps:
        return strings.triceps;
      case MuscleGroup.forearm:
        return strings.forearm;
      case MuscleGroup.leg:
        return strings.leg;
    }
  }
}

extension ExerciseDurationUnitExtension on ExerciseDurationUnit {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case ExerciseDurationUnit.second:
        return strings.second;
      case ExerciseDurationUnit.minute:
        return strings.minute;
    }
  }
}
