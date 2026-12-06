import 'package:gymtactx/features/exercise_catalog/model/exercise_ids.dart';
import '../../program/model/exercise.dart';

class WorkoutExerciseLibrary {
  const WorkoutExerciseLibrary();

  List<Exercise> get exercises => const [
    Exercise(
      name: 'Bench Press',
      id: ExerciseIds.benchPress,
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.chest,
      setCount: 3,
      repetitionCount: 12,
    ),
    Exercise(
      name: 'Lat Pulldown',
      id: ExerciseIds.latPulldown,
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.back,
      setCount: 3,
      repetitionCount: 12,
    ),
    Exercise(
      name: 'Squat',
      id: ExerciseIds.squat,
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.leg,
      setCount: 3,
      repetitionCount: 10,
    ),
    Exercise(
      name: 'Barbell Curl',
      id: ExerciseIds.barbellCurl,
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.biceps,
      setCount: 3,
      repetitionCount: 12,
    ),
    Exercise(
      name: 'Shoulder Press',
      id: ExerciseIds.shoulderPress,
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.shoulder,
      setCount: 3,
      repetitionCount: 12,
    ),
    Exercise(
      name: 'Triceps Pushdown',
      id: ExerciseIds.tricepsPushdown,
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.triceps,
      setCount: 3,
      repetitionCount: 12,
    ),
    Exercise(
      name: 'Dumbbell Row',
      id: ExerciseIds.dumbbellRow,
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.back,
      setCount: 3,
      repetitionCount: 10,
    ),
    Exercise(
      name: 'Leg Press',
      id: ExerciseIds.legPress,
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.leg,
      setCount: 3,
      repetitionCount: 12,
    ),
    Exercise(
      name: 'Plank',
      id: ExerciseIds.plank,
      category: ExerciseCategory.core,
      setCount: 3,
      duration: 45,
      durationUnit: ExerciseDurationUnit.second,
    ),
    Exercise(
      name: 'Treadmill',
      id: ExerciseIds.treadmill,
      category: ExerciseCategory.cardio,
      setCount: 1,
      duration: 20,
      durationUnit: ExerciseDurationUnit.minute,
    ),
    Exercise(
      name: 'Jump Squat',
      id: ExerciseIds.jumpSquat,
      category: ExerciseCategory.explosivePower,
      muscleGroup: MuscleGroup.leg,
      setCount: 3,
      repetitionCount: 10,
    ),
    Exercise(
      name: 'Shoulder Mobility',
      id: ExerciseIds.shoulderMobility,
      category: ExerciseCategory.mobility,
      muscleGroup: MuscleGroup.shoulder,
      setCount: 2,
      duration: 60,
      durationUnit: ExerciseDurationUnit.second,
    ),
  ];
}
