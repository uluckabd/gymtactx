import '../../program/model/exercise.dart';

class WorkoutExerciseLibrary {
  const WorkoutExerciseLibrary();

  List<Exercise> get exercises => const [
    Exercise(
      name: 'Bench Press',
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.chest,
      setCount: 3,
      repetitionCount: 12,
    ),
    Exercise(
      name: 'Lat Pulldown',
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.back,
      setCount: 3,
      repetitionCount: 12,
    ),
    Exercise(
      name: 'Squat',
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.leg,
      setCount: 3,
      repetitionCount: 10,
    ),
    Exercise(
      name: 'Barbell Curl',
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.biceps,
      setCount: 3,
      repetitionCount: 12,
    ),
    Exercise(
      name: 'Shoulder Press',
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.shoulder,
      setCount: 3,
      repetitionCount: 12,
    ),
    Exercise(
      name: 'Triceps Pushdown',
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.triceps,
      setCount: 3,
      repetitionCount: 12,
    ),
    Exercise(
      name: 'Dumbbell Row',
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.back,
      setCount: 3,
      repetitionCount: 10,
    ),
    Exercise(
      name: 'Leg Press',
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.leg,
      setCount: 3,
      repetitionCount: 12,
    ),
    Exercise(
      name: 'Plank',
      category: ExerciseCategory.core,
      setCount: 3,
      duration: 45,
      durationUnit: ExerciseDurationUnit.second,
    ),
    Exercise(
      name: 'Treadmill',
      category: ExerciseCategory.cardio,
      setCount: 1,
      duration: 20,
      durationUnit: ExerciseDurationUnit.minute,
    ),
    Exercise(
      name: 'Jump Squat',
      category: ExerciseCategory.explosivePower,
      muscleGroup: MuscleGroup.leg,
      setCount: 3,
      repetitionCount: 10,
    ),
    Exercise(
      name: 'Shoulder Mobility',
      category: ExerciseCategory.mobility,
      muscleGroup: MuscleGroup.shoulder,
      setCount: 2,
      duration: 60,
      durationUnit: ExerciseDurationUnit.second,
    ),
  ];
}
