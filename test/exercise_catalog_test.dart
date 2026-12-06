import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise_detail.dart';
import 'package:gymtactx/features/explore/service/explore_search_service.dart';
import 'package:gymtactx/features/program/data/program_mock_data.dart';
import 'package:gymtactx/features/workout/controller/workout_controller.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/model/workout_session_factory.dart';

void main() {
  test('catalog keeps existing detail IDs and matches program identity', () {
    final details = ExerciseCatalog.shared.details;
    expect(details.map((item) => item.id).toSet(), hasLength(details.length));
    expect(details.first.id, 'exercise_001');
    expect(sampleTrainingProgram.exercises.first.id, details.first.id);
    expect(() => details.first.instructions.clear(), throwsUnsupportedError);
    expect(
      () => ExerciseCatalog([details.first, details.first]),
      throwsArgumentError,
    );
  });

  test('search index is refreshed when the catalog snapshot changes', () {
    final original = ExerciseCatalog.shared.details.first;
    final catalog = ExerciseCatalog([original]);
    final search = ExploreSearchService(catalog: catalog);
    expect(search.search('bench press').first.title, original.exercise.name);
    catalog.replaceDetails([
      ExerciseDetail(
        id: original.id,
        exercise: Exercise(
          id: original.id,
          name: 'Catalog Rename Probe',
          category: original.exercise.category,
        ),
        description: '',
        difficulty: original.difficulty,
        equipment: original.equipment,
        instructions: const [],
      ),
    ]);
    expect(
      search.search('catalog rename probe').single.title,
      'Catalog Rename Probe',
    );
    expect(
      search.search('bench press').where((item) => item.exercise != null),
      isEmpty,
    );
  });

  test('history matches a renamed exercise by ID', () {
    final previous = WorkoutSessionFactory.free('Previous', [
      ExerciseCatalog.benchPress,
    ])..status = WorkoutSessionStatus.completed;
    previous.exercises.first.sets.first
      ..isCompleted = true
      ..weight = 45;
    final current = WorkoutSessionFactory.free('Current', [
      const Exercise(
        id: 'exercise_001',
        name: 'Renamed Press',
        category: ExerciseCategory.strength,
      ),
    ]);
    final controller = WorkoutController(
      session: current,
      workoutHistory: [previous],
    );
    addTearDown(controller.dispose);
    expect(
      controller
          .getPreviousSet(exercise: current.exercises.first, setIndex: 0)
          ?.weight,
      45,
    );
  });
}
