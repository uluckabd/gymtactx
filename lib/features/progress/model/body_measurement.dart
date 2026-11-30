import '../../../product/language/app_strings.dart';

enum MeasurementType { height, weight, waist, chest, shoulder, arm, leg, hip }

class BodyMeasurement {
  const BodyMeasurement({
    required this.type,
    required this.value,
    required this.date,
  });

  final MeasurementType type;
  final double value;
  final DateTime date;
}

extension MeasurementTypeExtension on MeasurementType {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case MeasurementType.height:
        return strings.height;
      case MeasurementType.weight:
        return strings.weight;
      case MeasurementType.waist:
        return strings.waist;
      case MeasurementType.chest:
        return strings.chest;
      case MeasurementType.shoulder:
        return strings.shoulder;
      case MeasurementType.arm:
        return strings.arm;
      case MeasurementType.leg:
        return strings.leg;
      case MeasurementType.hip:
        return strings.hip;
    }
  }

  String get unit {
    const strings = AppStrings();

    if (this == MeasurementType.weight) {
      return strings.kilogram;
    } else {
      return strings.centimeter;
    }
  }
}
