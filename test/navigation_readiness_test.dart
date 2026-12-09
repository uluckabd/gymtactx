import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/auth/session/startup_policy.dart';
import 'package:gymtactx/features/auth/view/login_page.dart';
import 'package:gymtactx/features/auth/view/member_register_page.dart';
import 'package:gymtactx/features/main/model/navigation_tab.dart';
import 'package:gymtactx/features/main/navigation/notification_destination.dart';
import 'package:gymtactx/features/main/view/main_page.dart';
import 'package:gymtactx/features/profile/model/user_profile.dart';
import 'package:gymtactx/features/settings/view/settings_page.dart';
import 'package:gymtactx/features/notifications/model/notification_type.dart';
import 'package:gymtactx/main.dart';
import 'package:gymtactx/product/language/app_strings.dart';

void main() {
  test('notification types map to the existing tabs and details', () {
    expect(
      NotificationType.values.map(notificationDestination),
      hasLength(NotificationType.values.length),
    );
    expect(notificationDestination(NotificationType.system), isNull);
    expect(
      notificationDestination(NotificationType.workout)?.tab,
      NavigationTab.workout,
    );
    expect(
      notificationDestination(NotificationType.campaign)?.tab,
      NavigationTab.explore,
    );
    expect(
      notificationDestination(NotificationType.personalRecord)?.tab,
      NavigationTab.statistics,
    );
    expect(
      notificationDestination(NotificationType.aiAnalysis)?.tab,
      NavigationTab.home,
    );
    expect(
      notificationDestination(NotificationType.gymAnnouncement)?.tab,
      NavigationTab.explore,
    );
    expect(notificationDestination(NotificationType.membership), (
      tab: NavigationTab.profile,
      detail: NotificationDetail.gym,
    ));
    expect(notificationDestination(NotificationType.gymFeedback), (
      tab: NavigationTab.home,
      detail: NotificationDetail.feedbackHistory,
    ));
  });

  testWidgets('restored signed-out startup uses Login as the root route', (
    tester,
  ) async {
    final session = AppSession.shared;
    session.startVerified((
      accountId: 'previous-account',
      gymId: 'previous-gym',
      memberId: 'previous-member',
    ));
    addTearDown(() => session.start(AppSession.demoIdentity));
    await tester.pumpWidget(
      const GymtactXApp(startup: StartupPolicy.restored(hasSession: false)),
    );
    final login = find.byType(LoginPage);
    expect(session.identity, isNull);
    expect(session.kind, isNull);
    expect(login, findsOneWidget);
    expect(find.byType(MainPage), findsNothing);
    expect(Navigator.of(tester.element(login)).canPop(), isFalse);
  });

  testWidgets('register returns to Login and logout clears the app stack', (
    tester,
  ) async {
    const strings = AppStrings();
    AppSession.shared.end();
    addTearDown(() => AppSession.shared.start(AppSession.demoIdentity));
    await tester.pumpWidget(
      const GymtactXApp(startup: StartupPolicy.restored(hasSession: false)),
    );
    await tester.pumpAndSettle();
    final register = find.text(strings.register);
    await tester.ensureVisible(register);
    await tester.tap(register);
    await tester.pumpAndSettle();
    expect(find.byType(MemberRegisterPage), findsOneWidget);
    final registrationContext = tester.element(find.byType(MemberRegisterPage));
    Navigator.of(registrationContext).pop();
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'demo');
    await tester.enterText(fields.at(1), 'password');
    final login = find.text(strings.login);
    await tester.ensureVisible(login);
    await tester.tap(login);
    await tester.pumpAndSettle();
    final main = find.byType(MainPage);
    final navigator = Navigator.of(tester.element(main));
    expect(navigator.canPop(), isFalse);

    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => SettingsPage(
          profile: UserProfile(
            username: 'demo',
            firstName: 'Demo',
            lastName: 'User',
            achievements: [],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final logout = find.text(strings.logout);
    await tester.scrollUntilVisible(logout, 250);
    await tester.tap(logout);
    await tester.pumpAndSettle();
    await tester.tap(find.text(strings.confirm));
    await tester.pumpAndSettle();
    expect(AppSession.shared.identity, isNull);
    expect(find.byType(MainPage, skipOffstage: false), findsNothing);
    expect(
      Navigator.of(tester.element(find.byType(LoginPage))).canPop(),
      isFalse,
    );
  });
}
