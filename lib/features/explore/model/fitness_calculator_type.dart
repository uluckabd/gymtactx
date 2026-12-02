import '../../../product/language/app_strings.dart';

enum FitnessCalculatorType { calories, bmi, macros, oneRepMax }

extension FitnessCalculatorTypeExtension on FitnessCalculatorType {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case FitnessCalculatorType.calories:
        return strings.calorieCalculator;
      case FitnessCalculatorType.bmi:
        return strings.bmiCalculator;
      case FitnessCalculatorType.macros:
        return strings.macroCalculator;
      case FitnessCalculatorType.oneRepMax:
        return strings.oneRepMaxCalculator;
    }
  }

  String get description {
    const strings = AppStrings();

    switch (this) {
      case FitnessCalculatorType.calories:
        return strings.calorieCalculatorDescription;
      case FitnessCalculatorType.bmi:
        return strings.bmiCalculatorDescription;
      case FitnessCalculatorType.macros:
        return strings.macroCalculatorDescription;
      case FitnessCalculatorType.oneRepMax:
        return strings.oneRepMaxCalculatorDescription;
    }
  }
}

enum CalculatorGender { male, female }

extension CalculatorGenderExtension on CalculatorGender {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case CalculatorGender.male:
        return strings.male;
      case CalculatorGender.female:
        return strings.female;
    }
  }
}

enum ActivityLevel {
  sedentary,
  lightlyActive,
  moderatelyActive,
  veryActive,
  extraActive,
}

extension ActivityLevelExtension on ActivityLevel {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case ActivityLevel.sedentary:
        return strings.sedentary;
      case ActivityLevel.lightlyActive:
        return strings.lightlyActive;
      case ActivityLevel.moderatelyActive:
        return strings.moderatelyActive;
      case ActivityLevel.veryActive:
        return strings.veryActive;
      case ActivityLevel.extraActive:
        return strings.extraActive;
    }
  }

  double get multiplier {
    switch (this) {
      case ActivityLevel.sedentary:
        return 1.2;
      case ActivityLevel.lightlyActive:
        return 1.375;
      case ActivityLevel.moderatelyActive:
        return 1.55;
      case ActivityLevel.veryActive:
        return 1.725;
      case ActivityLevel.extraActive:
        return 1.9;
    }
  }
}
