import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/auth/controller/password_reset_controller.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/home/model/gym_feedback.dart';

void main() {
  testWidgets('reset controller keeps the 60 second cooldown and cleans up', (
    tester,
  ) async {
    var now = DateTime(2025);
    final controller = PasswordResetController(now: () => now);
    final code = controller.sendCode();
    expect(controller.verify('1'), ResetCodeResult.invalidLength);
    expect(controller.verify('000000'), ResetCodeResult.incorrect);
    expect(controller.verify(code), ResetCodeResult.verified);
    expect(controller.secondsRemaining.value, 60);
    expect(controller.resendCode(), isNull);
    now = now.add(const Duration(seconds: 59));
    await tester.pump(const Duration(seconds: 59));
    expect(controller.secondsRemaining.value, 1);
    now = now.add(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(controller.secondsRemaining.value, 0);
    expect(controller.resendCode(), code);
    controller.reset();
    expect(controller.secondsRemaining.value, 0);
    controller.sendCode();
    controller.dispose();
    await tester.pump(const Duration(seconds: 60));
  });

  test(
    'account changes discard user data and restore fresh demo notifications',
    () {
      final app = AppSession();
      addTearDown(app.dispose);
      const first = (accountId: 'a', gymId: 'gym-a', memberId: 'a');
      const second = (accountId: 'b', gymId: 'gym-b', memberId: 'b');
      app.start(first);
      final initialUnread = app.notifications.unreadCount;
      app.notifications.markAllAsRead();
      app.favorites.toggleExercise('exercise_001');
      app.feedback.createFeedback(
        gymId: first.gymId,
        memberId: first.memberId,
        title: 'Account A feedback',
        description: 'Only account A',
        category: GymFeedbackCategory.cleaning,
      );

      app.start(second);
      expect(app.identity, second);
      expect(app.notifications.unreadCount, initialUnread);
      expect(app.favorites.isExerciseFavorite('exercise_001'), isFalse);
      expect(
        app.feedback.getFeedbackEntries(
          gymId: first.gymId,
          memberId: first.memberId,
        ),
        isEmpty,
      );
      expect(
        app.feedback.getFeedbackEntries(
          gymId: second.gymId,
          memberId: second.memberId,
        ),
        isEmpty,
      );
      app.end();
      expect(app.identity, isNull);
      expect(app.notifications.notifications, isEmpty);
    },
  );
}
