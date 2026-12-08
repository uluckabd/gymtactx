import 'package:flutter/foundation.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/program/model/training_day.dart';
import 'package:gymtactx/features/program/model/training_program.dart';
import 'package:gymtactx/features/program_requests/model/program_request_goal.dart';

class TrainingProgramBuilderController {
  TrainingProgramBuilderController({ExerciseCatalog? catalog})
    : catalog = catalog ?? ExerciseCatalog.shared;

  final ExerciseCatalog catalog;

  int _nextDayId = 2;

  final _trainingDays = ValueNotifier<List<TrainingDay>>(
    List.unmodifiable([
      TrainingDay(id: 'day_1', dayNumber: 1, exercises: const []),
    ]),
  );

  final _selectedGoal = ValueNotifier<ProgramRequestGoal>(
    ProgramRequestGoal.generalFitness,
  );

  ValueListenable<ProgramRequestGoal> get selectedGoal => _selectedGoal;

  void changeGoal(ProgramRequestGoal goal) {
    _selectedGoal.value = goal;
  }

  final _selectedDayIndex = ValueNotifier<int>(0);

  final _selectedMuscleGroup = ValueNotifier<MuscleGroup>(MuscleGroup.chest);

  final _selectedCategory = ValueNotifier<ExerciseCategory>(
    ExerciseCategory.strength,
  );

  ValueListenable<List<TrainingDay>> get trainingDays => _trainingDays;

  ValueListenable<int> get selectedDayIndex => _selectedDayIndex;

  ValueListenable<MuscleGroup> get selectedMuscleGroup => _selectedMuscleGroup;

  ValueListenable<ExerciseCategory> get selectedCategory => _selectedCategory;

  TrainingDay get selectedDay => _trainingDays.value[_selectedDayIndex.value];

  int get totalExerciseCount => _trainingDays.value.fold<int>(
    0,
    (total, day) => total + day.exerciseCount,
  );

  // Hareket kütüphanesini filtreleme

  List<Exercise> get availableExercises {
    return catalog.details.map((detail) => detail.exercise).where((exercise) {
      if (exercise.category != _selectedCategory.value) {
        return false;
      }

      if (exercise.category == ExerciseCategory.strength) {
        return exercise.muscleGroup == _selectedMuscleGroup.value;
      }

      return true;
    }).toList();
  }

  void changeMuscleGroup(MuscleGroup muscleGroup) {
    _selectedMuscleGroup.value = muscleGroup;
    _selectedCategory.value = ExerciseCategory.strength;
  }

  void changeCategory(ExerciseCategory category) {
    _selectedCategory.value = category;
  }

  // Antrenman günü ekleme

  void addDay() {
    final days = [..._trainingDays.value];

    days.add(
      TrainingDay(
        id: 'day_${_nextDayId++}',
        dayNumber: days.length + 1,
        exercises: const [],
      ),
    );

    _trainingDays.value = List.unmodifiable(days);
    _selectedDayIndex.value = days.length - 1;
  }

  void selectDay(int index) {
    if (index < 0 || index >= _trainingDays.value.length) {
      return;
    }

    _selectedDayIndex.value = index;
  }

  // Hareket ekleme

  bool containsExercise(String exerciseId) {
    return selectedDay.exercises.any((exercise) => exercise.id == exerciseId);
  }

  void addExercise(Exercise exercise) {
    if (containsExercise(exercise.id)) return;

    final isStrength = exercise.category == ExerciseCategory.strength;

    final isTimed =
        exercise.duration != null ||
        exercise.category == ExerciseCategory.cardio ||
        exercise.category == ExerciseCategory.mobility;

    final newExercise = Exercise(
      id: exercise.id,
      name: exercise.name,
      category: exercise.category,
      muscleGroup: exercise.muscleGroup,
      setCount: exercise.setCount ?? (isStrength ? 3 : 1),
      repetitionCount: isTimed ? null : exercise.repetitionCount ?? 12,
      duration: isTimed ? exercise.duration ?? 10 : null,
      durationUnit: isTimed
          ? exercise.durationUnit ?? ExerciseDurationUnit.minute
          : null,
    );

    _updateSelectedDay([...selectedDay.exercises, newExercise]);
  }

  // Hareket düzenleme

  bool updateExercise(Exercise exercise) {
    if (!containsExercise(exercise.id)) return false;

    if ((exercise.setCount ?? 0) <= 0) return false;

    final isTimed = exercise.durationUnit != null;

    if (isTimed && (exercise.duration ?? 0) <= 0) {
      return false;
    }

    if (!isTimed && (exercise.repetitionCount ?? 0) <= 0) {
      return false;
    }

    final exercises = selectedDay.exercises.map((item) {
      return item.id == exercise.id ? exercise : item;
    }).toList();

    _updateSelectedDay(exercises);

    return true;
  }

  // Hareket silme

  void removeExercise(String exerciseId) {
    if (!containsExercise(exerciseId)) return;

    final exercises = selectedDay.exercises
        .where((exercise) => exercise.id != exerciseId)
        .toList();

    _updateSelectedDay(exercises);
  }

  void _updateSelectedDay(List<Exercise> exercises) {
    final days = [..._trainingDays.value];

    final index = _selectedDayIndex.value;

    days[index] = days[index].copyWith(exercises: exercises);

    _trainingDays.value = List.unmodifiable(days);
  }

  bool removeDay(String dayId) {
    final days = [..._trainingDays.value];

    if (days.length <= 1) return false;

    final index = days.indexWhere((day) => day.id == dayId);

    if (index == -1) return false;

    final selectedId = selectedDay.id;

    days.removeAt(index);

    final updatedDays = [
      for (int i = 0; i < days.length; i++) days[i].copyWith(dayNumber: i + 1),
    ];

    final previousSelectedIndex = updatedDays.indexWhere(
      (day) => day.id == selectedId,
    );

    final nextSelectedIndex = previousSelectedIndex >= 0
        ? previousSelectedIndex
        : index.clamp(0, updatedDays.length - 1).toInt();

    _selectedDayIndex.value = nextSelectedIndex;

    _trainingDays.value = List.unmodifiable(updatedDays);

    return true;
  }

  void loadProgram(TrainingProgram program) {
    final days = program.trainingDays.isNotEmpty
        ? program.trainingDays
        : [
            TrainingDay(
              id: 'day_1',
              dayNumber: 1,
              exercises: program.exercises,
            ),
          ];

    _selectedDayIndex.value = 0;

    _trainingDays.value = List.unmodifiable([
      for (int i = 0; i < days.length; i++)
        TrainingDay(
          id: 'day_${i + 1}',
          dayNumber: i + 1,
          exercises: days[i].exercises,
        ),
    ]);

    _nextDayId = days.length + 1;

    _selectedGoal.value = program.goal ?? ProgramRequestGoal.generalFitness;
  }

  void dispose() {
    _trainingDays.dispose();
    _selectedDayIndex.dispose();
    _selectedMuscleGroup.dispose();
    _selectedCategory.dispose();
    _selectedGoal.dispose();
  }
}
