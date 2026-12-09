import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';

class TrainingDay {
  TrainingDay({
    required this.id,
    required this.dayNumber,
    required List<Exercise> exercises,
  }) : exercises = List.unmodifiable(exercises);

  final String id;
  final int dayNumber;

  final List<Exercise> exercises;

  int get exerciseCount => exercises.length;

  bool get isEmpty => exercises.isEmpty;

  TrainingDay copyWith({int? dayNumber, List<Exercise>? exercises}) {
    if ((dayNumber == null || dayNumber == this.dayNumber) &&
        (exercises == null || identical(exercises, this.exercises))) {
      return this;
    }

    return TrainingDay(
      id: id,
      dayNumber: dayNumber ?? this.dayNumber,
      exercises: exercises ?? this.exercises,
    );
  }
}
