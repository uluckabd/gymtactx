import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/auth/controller/password_reset_controller.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/explore/controller/explore_favorites_controller.dart';
import 'package:gymtactx/features/home/controller/gym_feedback_controller.dart';
import 'package:gymtactx/features/home/model/gym_feedback.dart';
import 'package:gymtactx/features/progress/data/measurement_store.dart';
import 'package:gymtactx/features/progress/model/body_measurement.dart';
import 'package:gymtactx/features/progress/widget/measurement_bottom_sheet.dart';
import 'package:gymtactx/features/workout/data/workout_history_store.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/product/state/save_operation.dart';

void main() {
  test(
    'failed workout write leaves history unchanged and can be retried',
    () async {
      var attempts = 0;
      final store = WorkoutHistoryStore(
        persist: (_) async {
          if (++attempts == 1) throw StateError('unavailable');
        },
      );
      final session = WorkoutSession(
        title: 'Draft',
        type: WorkoutSessionType.free,
        exercises: [],
        status: WorkoutSessionStatus.completed,
      );
      expect(
        await store.saveCompletedAsync(session, isCurrent: () => true),
        SaveResult.failed,
      );
      expect(store.sessions, isEmpty);
      expect(session.title, 'Draft');
      expect(
        await store.saveCompletedAsync(session, isCurrent: () => true),
        SaveResult.saved,
      );
      expect(store.sessions.single.title, 'Draft');
    },
  );

  test(
    'measurement coalesces duplicate submissions and ignores stale results',
    () async {
      final response = Completer<void>();
      final store = MeasurementStore(persist: (_) => response.future);
      addTearDown(store.dispose);
      final draft = BodyMeasurement(
        type: MeasurementType.weight,
        value: 80,
        date: DateTime(2025),
      );
      var current = true;
      final first = store.saveAsync(draft, isCurrent: () => current);
      expect(
        await store.saveAsync(draft, isCurrent: () => current),
        SaveResult.busy,
      );
      current = false;
      response.complete();
      expect(await first, SaveResult.stale);
      expect(store.measurements(MeasurementType.weight).value, isEmpty);
    },
  );

  test(
    'feedback from the previous account cannot overwrite the new account',
    () async {
      final response = Completer<void>();
      final controller = GymFeedbackController(
        persist: (draft) {
          return draft.memberId == 'old'
              ? response.future
              : Future<void>.value();
        },
      );
      addTearDown(controller.dispose);
      GymFeedback draft(String memberId) => controller.draftFeedback(
        gymId: 'gym',
        memberId: memberId,
        title: memberId,
        description: 'draft',
        category: GymFeedbackCategory.cleaning,
      );
      final first = controller.saveFeedback(
        draft('old'),
        isCurrent: () => true,
      );
      controller.clearFeedbackEntries();
      expect(
        await controller.saveFeedback(draft('new'), isCurrent: () => true),
        SaveResult.saved,
      );
      response.complete();
      expect(await first, SaveResult.stale);
      expect(
        controller.getFeedbackEntries(gymId: 'gym', memberId: 'old'),
        isEmpty,
      );
      expect(
        controller.getFeedbackEntries(gymId: 'gym', memberId: 'new'),
        hasLength(1),
      );
    },
  );

  testWidgets('measurement form keeps input after failure and retries once', (
    tester,
  ) async {
    final first = Completer<SaveResult>();
    var attempts = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => MeasurementBottomSheet(
                  initialType: MeasurementType.weight,
                  onSave: (_) => ++attempts == 1
                      ? first.future
                      : Future.value(SaveResult.saved),
                ),
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final input = find.byType(TextFormField);
    await tester.enterText(input, '83,5');
    tester.testTextInput.hide();
    final save = find.byType(ElevatedButton);
    await tester.ensureVisible(save);
    await tester.tap(save);
    await tester.pump();
    expect(tester.widget<ElevatedButton>(save).onPressed, isNull);
    first.complete(SaveResult.failed);
    await tester.pumpAndSettle();
    expect(tester.widget<TextFormField>(input).controller?.text, '83,5');
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(attempts, 2);
    expect(find.byType(MeasurementBottomSheet), findsNothing);
  });

  test('catalog replacement refreshes the favorites snapshot', () {
    final first = ExerciseCatalog.shared.details.first;
    final catalog = ExerciseCatalog([first]);
    final favorites = ExploreFavoritesController(catalog: catalog);
    addTearDown(catalog.dispose);
    addTearDown(favorites.dispose);
    favorites.toggleExercise(first.id);
    expect(favorites.favoriteExercises, hasLength(1));
    catalog.replaceDetails([]);
    expect(favorites.favoriteExercises, isEmpty);
    catalog.replaceDetails([first]);
    expect(favorites.favoriteExercises.single.id, first.id);
  });

  test(
    'remote password reset request cannot restart countdown after disposal',
    () async {
      final response = Completer<void>();
      final controller = PasswordResetController.withOperations(
        send: (_) => response.future,
        verify: (_, _) async => true,
        resetPassword: (_, _) async {},
      );
      final request = controller.requestCode('person@example.com');
      controller.dispose();
      response.complete();
      expect(await request, isNull);
    },
  );
}
