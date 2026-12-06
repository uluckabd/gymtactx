import 'package:gymtactx/features/exercise_catalog/model/exercise_ids.dart';
import '../../program/model/exercise.dart';
import '../model/workout_exercise.dart';
import '../model/workout_session.dart';
import '../model/workout_session_factory.dart';

WorkoutSession createSampleWorkout() {
  return WorkoutSession(
    title: 'Sırt & Biceps',
    programName: 'Kas Gelişim Programı',
    trainerName: 'Ahmet Hoca',
    type: WorkoutSessionType.planned,
    estimatedMinutes: 60,
    exercises: [
      _plannedExercise(
        name: 'Lat Pulldown',
        id: ExerciseIds.latPulldown,
        muscleGroup: MuscleGroup.back,
        setCount: 4,
        repetitions: 12,
        weight: 45,
      ),
      _plannedExercise(
        name: 'Seated Cable Row',
        id: ExerciseIds.seatedCableRow,
        muscleGroup: MuscleGroup.back,
        setCount: 3,
        repetitions: 12,
        weight: 40,
      ),
      _plannedExercise(
        name: 'Dumbbell Row',
        id: ExerciseIds.dumbbellRow,
        muscleGroup: MuscleGroup.back,
        setCount: 3,
        repetitions: 10,
        weight: 20,
      ),
      _plannedExercise(
        name: 'Barbell Curl',
        id: ExerciseIds.barbellCurl,
        muscleGroup: MuscleGroup.biceps,
        setCount: 3,
        repetitions: 12,
        weight: 25,
      ),
      _plannedExercise(
        name: 'Hammer Curl',
        id: ExerciseIds.hammerCurl,
        muscleGroup: MuscleGroup.biceps,
        setCount: 3,
        repetitions: 12,
        weight: 12,
      ),
    ],
  );
}

WorkoutExercise _plannedExercise({
  required String name,
  required String id,
  required MuscleGroup muscleGroup,
  required int setCount,
  required int repetitions,
  required double weight,
}) => WorkoutSessionFactory.exercise(
  Exercise(
    name: name,
    id: id,
    category: ExerciseCategory.strength,
    muscleGroup: muscleGroup,
    setCount: setCount,
    repetitionCount: repetitions,
  ),
  weight: weight,
);
