import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/view/free_workout_page.dart';
import 'package:gymtactx/features/workout/view/workout_history_page.dart';
import 'package:gymtactx/product/language/app_strings.dart';

void main() {
  testWidgets(
    'Free workout updates the start button and search independently',
    (tester) async {
      const strings = AppStrings();
      await tester.pumpWidget(const MaterialApp(home: FreeWorkoutPage()));
      await tester.pumpAndSettle();

      final fields = find.byType(TextField);
      final startButton = find.ancestor(
        of: find.text(strings.startWorkout),
        matching: find.byWidgetPredicate((widget) => widget is ElevatedButton),
      );
      final benchPress = find.text('Bench Press');

      await tester.tap(benchPress);
      await tester.pumpAndSettle();
      expect(tester.widget<ElevatedButton>(startButton).onPressed, isNotNull);

      await tester.enterText(fields.first, ' ');
      await tester.pumpAndSettle();
      expect(tester.widget<ElevatedButton>(startButton).onPressed, isNull);
      expect(benchPress, findsOneWidget);

      await tester.enterText(fields.at(1), 'No matching exercise');
      await tester.pumpAndSettle();
      expect(find.text(strings.noMatchingExercises), findsOneWidget);
      expect(tester.widget<ElevatedButton>(startButton).onPressed, isNull);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(benchPress, findsOneWidget);

      await tester.enterText(fields.first, 'Workout');
      await tester.pumpAndSettle();
      expect(tester.widget<ElevatedButton>(startButton).onPressed, isNotNull);
    },
  );

  testWidgets(
    'Workout history refreshes cached filters when its list changes',
    (tester) async {
      const strings = AppStrings();
      final workouts = [
        WorkoutSession(
          title: 'Planned session',
          type: WorkoutSessionType.planned,
          exercises: [],
        )..finishedAt = DateTime(2026, 1, 1),
      ];

      Future<void> showHistory() async {
        await tester.pumpWidget(
          MaterialApp(home: WorkoutHistoryPage(workouts: workouts)),
        );
        await tester.pumpAndSettle();
      }

      await showHistory();
      await tester.tap(
        find.widgetWithText(ChoiceChip, strings.freeWorkoutType),
      );
      await tester.pumpAndSettle();
      expect(find.text('Planned session'), findsNothing);

      workouts.add(
        WorkoutSession(
          title: 'Free session',
          type: WorkoutSessionType.free,
          exercises: [],
        )..finishedAt = DateTime(2026, 2, 1),
      );
      await showHistory();
      expect(find.text('Free session'), findsOneWidget);
      expect(find.text('Planned session'), findsNothing);
    },
  );
}
