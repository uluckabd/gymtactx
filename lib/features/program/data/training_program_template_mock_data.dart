import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/program/model/exercise.dart';
import 'package:gymtactx/features/program/model/training_day.dart';
import 'package:gymtactx/features/program/model/training_program.dart';
import 'package:gymtactx/features/program/model/training_program_template.dart';
import 'package:gymtactx/features/program_requests/model/program_request_goal.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class TrainingProgramTemplateMockData {
  TrainingProgramTemplateMockData._();

  static const _strings = AppStrings();

  static List<TrainingProgramTemplate> getTemplates() {
    final exercises = ExerciseCatalog.shared.details
        .map((detail) => detail.exercise)
        .toList();

    List<Exercise> strength(
      List<MuscleGroup> groups, {
      int sets = 3,
      int reps = 12,
    }) {
      return [
        for (final group in groups)
          ...exercises
              .where(
                (exercise) =>
                    exercise.category == ExerciseCategory.strength &&
                    exercise.muscleGroup == group,
              )
              .take(2)
              .map(
                (exercise) => Exercise(
                  id: exercise.id,
                  name: exercise.name,
                  category: exercise.category,
                  muscleGroup: exercise.muscleGroup,
                  setCount: sets,
                  repetitionCount: reps,
                ),
              ),
      ];
    }

    final cardio = exercises
        .where((exercise) => exercise.category == ExerciseCategory.cardio)
        .take(3)
        .map(
          (exercise) => Exercise(
            id: exercise.id,
            name: exercise.name,
            category: exercise.category,
            setCount: 1,
            duration: 15,
            durationUnit: ExerciseDurationUnit.minute,
          ),
        )
        .toList();

    return [
      _createTemplate(
        id: 'template_full_body',
        name: _strings.templateFullBody,
        description: _strings.templateFullBodyDescription,
        iconKey: 'dumbbell',
        durationWeeks: 4,
        goal: ProgramRequestGoal.generalFitness,
        days: [
          strength([MuscleGroup.chest, MuscleGroup.back, MuscleGroup.leg]),
          strength([MuscleGroup.shoulder, MuscleGroup.back, MuscleGroup.leg]),
          strength([MuscleGroup.chest, MuscleGroup.shoulder, MuscleGroup.leg]),
        ],
      ),

      _createTemplate(
        id: 'template_strength',
        name: _strings.templateStrength,
        description: _strings.templateStrengthDescription,
        iconKey: 'biceps-flexed',
        durationWeeks: 6,
        goal: ProgramRequestGoal.strengthGain,
        days: [
          strength([MuscleGroup.chest, MuscleGroup.back], sets: 4, reps: 5),
          strength([MuscleGroup.leg, MuscleGroup.shoulder], sets: 4, reps: 5),
        ],
      ),

      _createTemplate(
        id: 'template_cardio',
        name: _strings.templateCardio,
        description: _strings.templateCardioDescription,
        iconKey: 'heart-pulse',
        durationWeeks: 4,
        goal: ProgramRequestGoal.endurance,
        days: [cardio, cardio, cardio],
      ),

      _createTemplate(
        id: 'template_hypertrophy',
        name: _strings.templateHypertrophy,
        description: _strings.templateHypertrophyDescription,
        iconKey: 'chart-no-axes-column-increasing',
        durationWeeks: 8,
        goal: ProgramRequestGoal.muscleGain,
        days: [
          strength([MuscleGroup.chest, MuscleGroup.triceps]),
          strength([MuscleGroup.back, MuscleGroup.biceps]),
          strength([MuscleGroup.shoulder, MuscleGroup.leg]),
        ],
      ),

      _createTemplate(
        id: 'template_push_pull_legs',
        name: _strings.templatePushPullLegs,
        description: _strings.templatePushPullLegsDescription,
        iconKey: 'layers',
        durationWeeks: 8,
        goal: ProgramRequestGoal.muscleGain,
        days: [
          strength([
            MuscleGroup.chest,
            MuscleGroup.shoulder,
            MuscleGroup.triceps,
          ]),
          strength([MuscleGroup.back, MuscleGroup.biceps, MuscleGroup.forearm]),
          strength([MuscleGroup.leg]),
        ],
      ),
    ].where((template) => template.program.totalExerciseCount > 0).toList();
  }

  static TrainingProgramTemplate _createTemplate({
    required String id,
    required String name,
    required String description,
    required String iconKey,
    required int durationWeeks,
    required ProgramRequestGoal goal,
    required List<List<Exercise>> days,
  }) {
    final validDays = days.where((day) => day.isNotEmpty).toList();

    final trainingDays = List<TrainingDay>.generate(
      validDays.length,
      (index) => TrainingDay(
        id: '${id}_day_${index + 1}',
        dayNumber: index + 1,
        exercises: validDays[index],
      ),
    );

    return TrainingProgramTemplate(
      id: id,
      description: description,
      iconKey: iconKey,
      program: TrainingProgram(
        name: name,
        trainerName: _strings.templateTrainerName,
        durationWeeks: durationWeeks,
        goal: goal,
        trainingDays: List.unmodifiable(trainingDays),
        exercises: List.unmodifiable(
          trainingDays.expand((day) => day.exercises),
        ),
      ),
    );
  }
}
