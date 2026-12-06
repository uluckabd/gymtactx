import 'package:gymtactx/features/exercise_catalog/model/exercise_ids.dart';
import '../../program/model/exercise.dart';
import '../model/scheduled_workout.dart';

List<ScheduledWorkout> createSampleWorkouts(DateTime today) {
  return [
    ScheduledWorkout(
      date: DateTime(today.year, today.month, today.day - 6),
      title: 'Göğüs & Triceps',
      category: ExerciseCategory.strength,
      estimatedMinutes: 60,
      status: WorkoutStatus.completed,
      exercises: const [
        Exercise(
          name: 'Bench Press',
          id: ExerciseIds.benchPress,
          category: ExerciseCategory.strength,
          muscleGroup: MuscleGroup.chest,
          setCount: 4,
          repetitionCount: 12,
        ),
        Exercise(
          name: 'Cable Fly',
          id: ExerciseIds.cableFly,
          category: ExerciseCategory.strength,
          muscleGroup: MuscleGroup.chest,
          setCount: 3,
          repetitionCount: 15,
        ),
        Exercise(
          name: 'Triceps Pushdown',
          id: ExerciseIds.tricepsPushdown,
          category: ExerciseCategory.strength,
          muscleGroup: MuscleGroup.triceps,
          setCount: 3,
          repetitionCount: 12,
        ),
      ],
    ),
    ScheduledWorkout(
      date: DateTime(today.year, today.month, today.day - 4),
      title: 'Kardiyo',
      category: ExerciseCategory.cardio,
      estimatedMinutes: 35,
      status: WorkoutStatus.missed,
      exercises: const [
        Exercise(
          name: 'Treadmill',
          id: ExerciseIds.treadmill,
          category: ExerciseCategory.cardio,
          duration: 20,
          durationUnit: ExerciseDurationUnit.minute,
        ),
        Exercise(
          name: 'Cycling',
          id: ExerciseIds.cycling,
          category: ExerciseCategory.cardio,
          duration: 15,
          durationUnit: ExerciseDurationUnit.minute,
        ),
      ],
    ),
    ScheduledWorkout(
      date: DateTime(today.year, today.month, today.day - 2),
      title: 'Bacak',
      category: ExerciseCategory.strength,
      estimatedMinutes: 50,
      status: WorkoutStatus.completed,
      exercises: const [
        Exercise(
          name: 'Squat',
          id: ExerciseIds.squat,
          category: ExerciseCategory.strength,
          muscleGroup: MuscleGroup.leg,
          setCount: 4,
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
      ],
    ),
    ScheduledWorkout(
      date: today,
      title: 'Sırt & Biceps',
      category: ExerciseCategory.strength,
      estimatedMinutes: 60,
      status: WorkoutStatus.planned,
      exercises: const [
        Exercise(
          name: 'Lat Pulldown',
          id: ExerciseIds.latPulldown,
          category: ExerciseCategory.strength,
          muscleGroup: MuscleGroup.back,
          setCount: 4,
          repetitionCount: 12,
        ),
        Exercise(
          name: 'Seated Cable Row',
          id: ExerciseIds.seatedCableRow,
          category: ExerciseCategory.strength,
          muscleGroup: MuscleGroup.back,
          setCount: 3,
          repetitionCount: 12,
        ),
        Exercise(
          name: 'Barbell Curl',
          id: ExerciseIds.barbellCurl,
          category: ExerciseCategory.strength,
          muscleGroup: MuscleGroup.biceps,
          setCount: 3,
          repetitionCount: 12,
        ),
      ],
    ),
    ScheduledWorkout(
      date: DateTime(today.year, today.month, today.day + 2),
      title: 'Karın & Core',
      category: ExerciseCategory.core,
      estimatedMinutes: 30,
      status: WorkoutStatus.planned,
      exercises: const [
        Exercise(
          name: 'Plank',
          id: ExerciseIds.plank,
          category: ExerciseCategory.core,
          setCount: 3,
          duration: 45,
          durationUnit: ExerciseDurationUnit.second,
        ),
        Exercise(
          name: 'Crunch',
          id: ExerciseIds.crunch,
          category: ExerciseCategory.core,
          setCount: 3,
          repetitionCount: 20,
        ),
        Exercise(
          name: 'Leg Raise',
          id: ExerciseIds.legRaise,
          category: ExerciseCategory.core,
          setCount: 3,
          repetitionCount: 15,
        ),
      ],
    ),
  ];
}
