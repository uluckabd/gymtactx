import '../model/fitness_calculator_type.dart';

class FitnessCalculatorService {
  const FitnessCalculatorService();

  // Günlük kalori

  CalorieResult calculateCalories({
    required double weight,
    required double height,
    required int age,
    required CalculatorGender gender,
    required ActivityLevel activityLevel,
  }) {
    final double genderConstant = gender == CalculatorGender.male ? 5 : -161;

    final double restingEnergy =
        (10 * weight) + (6.25 * height) - (5 * age) + genderConstant;

    final double dailyEnergy = restingEnergy * activityLevel.multiplier;

    return CalorieResult(
      restingEnergy: restingEnergy,
      dailyEnergy: dailyEnergy,
    );
  }

  // Vücut kitle indeksi

  double calculateBmi({required double weight, required double height}) {
    final double heightInMeters = height / 100;

    return weight / (heightInMeters * heightInMeters);
  }

  // Makro besin dağılımı

  MacroResult calculateMacros({
    required double calories,
    required double proteinPercentage,
    required double carbohydratePercentage,
    required double fatPercentage,
  }) {
    final double proteinCalories = calories * proteinPercentage / 100;

    final double carbohydrateCalories = calories * carbohydratePercentage / 100;

    final double fatCalories = calories * fatPercentage / 100;

    return MacroResult(
      proteinGrams: proteinCalories / 4,
      carbohydrateGrams: carbohydrateCalories / 4,
      fatGrams: fatCalories / 9,
    );
  }

  // Tahmini maksimum ağırlık - Epley

  double calculateOneRepMax({
    required double weight,
    required int repetitions,
  }) {
    if (repetitions == 1) {
      return weight;
    }

    return weight * (1 + repetitions / 30);
  }
}

class CalorieResult {
  const CalorieResult({required this.restingEnergy, required this.dailyEnergy});

  final double restingEnergy;
  final double dailyEnergy;
}

class MacroResult {
  const MacroResult({
    required this.proteinGrams,
    required this.carbohydrateGrams,
    required this.fatGrams,
  });

  final double proteinGrams;
  final double carbohydrateGrams;
  final double fatGrams;
}
