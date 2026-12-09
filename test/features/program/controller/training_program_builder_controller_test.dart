import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/program/controller/training_program_builder_controller.dart';
import 'package:gymtactx/features/program/model/training_day.dart';
import 'package:gymtactx/features/program/model/training_program.dart';
import 'package:gymtactx/features/program_requests/model/program_request_goal.dart';

void main() {
  const squat = Exercise(
    id: 'squat',
    name: 'Squat',
    category: ExerciseCategory.strength,
    muscleGroup: MuscleGroup.leg,
  );
  late TrainingProgramBuilderController controller;

  setUp(() => controller = TrainingProgramBuilderController());
  tearDown(() => controller.dispose());

  test('Gün eklenir, seçilir ve silindikten sonra yeniden numaralanır', () {
    final first = controller.selectedDay.id;
    expect(controller.removeDay(first), isFalse);
    expect(() => controller.trainingDays.value.clear(), throwsUnsupportedError);
    controller.addDay();
    final second = controller.selectedDay.id;
    controller.addDay();
    final third = controller.selectedDay.id;
    controller.selectDay(1);
    expect(controller.selectedDay.id, second);
    controller.selectDay(10);
    expect(controller.selectedDay.id, second);

    expect(controller.removeDay(first), isTrue);
    expect(controller.selectedDay.id, second);
    expect(controller.selectedDayIndex.value, 0);
    expect(controller.trainingDays.value.map((day) => day.dayNumber), [1, 2]);
    expect(controller.removeDay(second), isTrue);
    expect(controller.selectedDay.id, third);
  });

  test('Hareket eklenir, düzenlenir ve silinir', () {
    controller.addExercise(squat);
    expect(controller.selectedDay.exercises.single.setCount, 3);
    expect(controller.selectedDay.exercises.single.repetitionCount, 12);

    const invalid = Exercise(
      id: 'squat',
      name: 'Squat',
      category: ExerciseCategory.strength,
      setCount: 0,
      repetitionCount: 8,
    );
    const updated = Exercise(
      id: 'squat',
      name: 'Squat',
      category: ExerciseCategory.strength,
      setCount: 4,
      repetitionCount: 8,
    );
    expect(controller.updateExercise(invalid), isFalse);
    expect(controller.updateExercise(updated), isTrue);
    expect(controller.selectedDay.exercises.single, same(updated));

    final days = controller.trainingDays.value;
    controller.removeExercise('missing');
    expect(controller.trainingDays.value, same(days));
    controller.removeExercise(squat.id);
    expect(controller.totalExerciseCount, 0);
    expect(controller.updateExercise(updated), isFalse);
  });

  test('Hareket aynı güne bir kez, farklı günlere ayrı ayrı eklenir', () {
    controller.addExercise(squat);
    controller.addExercise(squat);
    expect(controller.totalExerciseCount, 1);
    controller.addDay();
    controller.addExercise(squat);
    expect(controller.totalExerciseCount, 2);
    expect(controller.trainingDays.value.map((day) => day.exerciseCount), [
      1,
      1,
    ]);
  });

  test(
    'Mevcut programın günleri, hareketleri ve hedefi düzenlemeye yüklenir',
    () {
      final goal = ProgramRequestGoal.values.firstWhere(
        (goal) => goal != ProgramRequestGoal.generalFitness,
      );
      final day = TrainingDay(
        id: 'saved_day',
        dayNumber: 1,
        exercises: [squat],
      );
      controller.addDay();
      controller.loadProgram(
        TrainingProgram(
          name: 'Mevcut program',
          trainerName: 'Antrenör',
          durationWeeks: 4,
          exercises: const [],
          goal: goal,
          trainingDays: [day],
        ),
      );

      expect(controller.selectedDayIndex.value, 0);
      expect(controller.selectedGoal.value, goal);
      expect(controller.selectedDay, same(day));
      expect(controller.selectedDay.exercises, [squat]);
      controller.addDay();
      expect(
        controller.trainingDays.value.map((day) => day.id).toSet(),
        hasLength(2),
      );
      controller.selectDay(0);
      controller.removeExercise(squat.id);
      expect(day.exercises, [squat]);
    },
  );

  test('Gün içermeyen eski programın hareketleri ilk güne yüklenir', () {
    controller.loadProgram(
      const TrainingProgram(
        name: 'Eski program',
        trainerName: 'Antrenör',
        durationWeeks: 4,
        exercises: [squat],
      ),
    );
    expect(controller.trainingDays.value, hasLength(1));
    expect(controller.selectedDay.exercises, [squat]);
    expect(controller.selectedGoal.value, ProgramRequestGoal.generalFitness);
  });
}
