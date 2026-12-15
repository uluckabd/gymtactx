import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/auth/data/demo_account.dart';
import 'package:gymtactx/features/coach_ai_assistant/widget/coach_assistant_card.dart';
import 'package:gymtactx/features/auth/session/startup_policy.dart';
import 'package:gymtactx/features/auth/view/login_page.dart';
import 'package:gymtactx/features/coach/main/view/coach_main_page.dart';
import 'package:gymtactx/features/home/model/gym_feedback.dart';
import 'package:gymtactx/features/main/view/main_page.dart';
import 'package:gymtactx/main.dart';
import 'package:gymtactx/product/language/app_strings.dart';

const _strings = AppStrings();

void main() {
  final session = AppSession.shared;

  setUp(() => session.start(AppSession.demoIdentity));
  tearDown(() => session.start(AppSession.demoIdentity));

  testWidgets('Default debug login normalizes Turkish aliases and clears coach state',
      (tester) async {
    await tester.pumpWidget(const GymtactXApp());
    await tester.pumpAndSettle();
    _expectRoot(tester, LoginPage);
    final generation = session.generation;
    await _submitLogin(tester, 'Antrenör', 'wrong');
    expect(session.generation, generation);
    expect(session.demoRole, isNull);
    await _submitLogin(tester, '  ANTRENÖR  ', '123456');
    _expectRoot(tester, CoachMainPage);
    expect(session.identity?.accountId, DemoAccount.coachUsername);
    expect(session.demoRole, DemoAccountRole.coach);
    final assistant = tester.widget<CoachAssistantCard>(
        find.byType(CoachAssistantCard)).controller;
    expect(assistant.active, isTrue);
    await _logout(tester);
    expect(assistant.active, isFalse);
    expect(session.demoRole, isNull);
    await _submitLogin(tester, 'ÜYE', '123456');
    _expectRoot(tester, MainPage);
    expect(session.identity?.accountId, 'uye');
    expect(session.demoRole, DemoAccountRole.member);
    expect(find.byType(CoachMainPage, skipOffstage: false), findsNothing);
  });

  for (final entry in {'antrenor': CoachMainPage, 'uye': MainPage}.entries) {
    testWidgets('Restored demo session keeps ${entry.key} role', (tester) async {
      session.startDemo(entry.key);
      final generation = session.generation;
      await tester.pumpWidget(const GymtactXApp(
        demoMode: true,
        startup: StartupPolicy.restored(hasSession: true),
      ));
      await tester.pumpAndSettle();
      _expectRoot(tester, entry.value);
      expect(session.generation, generation);
    });
  }

  testWidgets(
    'Demo login routes each account and clears both sessions on logout',
    (tester) async {
      await tester.pumpWidget(
        const GymtactXApp(demoMode: true, coachPreview: true),
      );
      await tester.pumpAndSettle();
      expect(session.identity, isNull);
      _expectRoot(tester, LoginPage);

      await _submitLogin(tester, 'uye', '123456');
      _expectRoot(tester, MainPage);
      expect(session.kind, SessionKind.demo);
      expect(session.identity, (
        accountId: 'uye',
        gymId: AppSession.demoIdentity.gymId,
        memberId: AppSession.demoIdentity.memberId,
      ));

      final unreadCount = session.notifications.unreadCount;
      expect(unreadCount, greaterThan(0));
      final memberOnly = session.notifications.notifications
          .where((n) => n.id.startsWith('social:') && !n.isRead)
          .map((n) => n.id).toSet();
      expect(memberOnly, hasLength(1));
      final commonUnread = session.notifications.notifications
          .where((n) => !n.isRead && !memberOnly.contains(n.id))
          .map((n) => n.id).toSet();
      session.notifications.markAllAsRead();
      session.favorites.toggleExercise('exercise_001');
      session.feedback.createFeedback(
        gymId: AppSession.demoIdentity.gymId,
        memberId: AppSession.demoIdentity.memberId,
        title: 'Member feedback',
        description: 'Private to the member session',
        category: GymFeedbackCategory.cleaning,
      );

      await _logout(tester);
      _expectRoot(tester, LoginPage);
      expect(find.byType(MainPage, skipOffstage: false), findsNothing);
      expect(session.identity, isNull);
      expect(session.notifications.notifications, isEmpty);

      await _submitLogin(tester, 'antrenor', '123456');
      _expectRoot(tester, CoachMainPage);
      final coach = tester.widget<CoachMainPage>(find.byType(CoachMainPage));
      expect(coach.gymId, AppSession.demoIdentity.gymId);
      expect(coach.coachId, 'coach_001');
      expect(session.identity?.accountId, 'antrenor');
      expect(session.kind, SessionKind.demo);
      expect(session.notifications.unreadCount, unreadCount - memberOnly.length);
      expect(session.notifications.notifications.map((n) => n.id)
          .where(memberOnly.contains), isEmpty);
      expect(session.notifications.notifications.where((n) => !n.isRead)
          .map((n) => n.id), unorderedEquals(commonUnread));
      expect(session.favorites.isExerciseFavorite('exercise_001'), isFalse);
      expect(
        session.feedback.getFeedbackEntries(
          gymId: AppSession.demoIdentity.gymId,
          memberId: AppSession.demoIdentity.memberId,
        ),
        isEmpty,
      );

      await _logout(tester);
      _expectRoot(tester, LoginPage);
      expect(find.byType(CoachMainPage, skipOffstage: false), findsNothing);
      expect(session.identity, isNull);
      expect(session.notifications.notifications, isEmpty);
      await _submitLogin(tester, 'uye', '123456');
      _expectRoot(tester, MainPage);
    },
  );

  testWidgets('Demo login rejects unknown accounts and incorrect passwords', (
    tester,
  ) async {
    await tester.pumpWidget(const GymtactXApp(demoMode: true));
    await tester.pumpAndSettle();
    final generation = session.generation;

    await _submitLogin(tester, 'unknown', '123456');
    expect(find.text(_strings.invalidLoginCredentials), findsOneWidget);
    await _submitLogin(tester, 'antrenor', '123456 ');
    expect(find.text(_strings.invalidLoginCredentials), findsOneWidget);
    _expectRoot(tester, LoginPage);
    expect(session.identity, isNull);
    expect(session.generation, generation);
  });

  testWidgets('Named demo credentials are disabled outside demo mode', (
    tester,
  ) async {
    await tester.pumpWidget(
      const GymtactXApp(
        demoMode: false,
        startup: StartupPolicy.restored(hasSession: false),
      ),
    );
    await tester.pumpAndSettle();

    for (final username in ['uye', 'antrenor', 'antrenör', 'unknown']) {
      await _submitLogin(tester, username, '123456');
      expect(find.text(_strings.invalidLoginCredentials), findsOneWidget);
      _expectRoot(tester, LoginPage);
      expect(session.identity, isNull);
    }
  });
}

Future<void> _submitLogin(
  WidgetTester tester,
  String username,
  String password,
) async {
  final fields = find.byType(TextFormField);
  await tester.enterText(fields.at(0), username);
  await tester.enterText(fields.at(1), password);
  final login = find.text(_strings.login);
  await tester.ensureVisible(login);
  await tester.tap(login);
  await tester.pumpAndSettle();
}

Future<void> _logout(WidgetTester tester) async {
  await tester.tap(find.text(_strings.profile));
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip(_strings.settings));
  await tester.pumpAndSettle();
  final logout = find.text(_strings.logout);
  await tester.scrollUntilVisible(logout, 250);
  await tester.tap(logout);
  await tester.pumpAndSettle();
  await tester.tap(find.text(_strings.confirm));
  await tester.pumpAndSettle();
}

void _expectRoot(WidgetTester tester, Type page) {
  final root = find.byType(page);
  expect(root, findsOneWidget);
  expect(Navigator.of(tester.element(root)).canPop(), isFalse);
}
