import 'package:flutter/material.dart';
import 'package:gymtactx/features/achievements/view/achievements_page.dart';
import 'package:gymtactx/features/calendar/view/calendar_page.dart';
import 'package:gymtactx/features/notifications/view/notifications_page.dart';
import 'package:gymtactx/features/profile/model/user_profile.dart';
import 'package:gymtactx/features/profile/view/profile_page.dart';
import 'package:gymtactx/features/settings/view/settings_page.dart';
import 'package:gymtactx/features/social/view/social_hub_page.dart';
import 'package:gymtactx/features/statistics/widget/personal_records_view.dart';
import 'package:gymtactx/features/workout/view/workout_summary_page.dart';
import 'package:gymtactx/product/theme/theme_controller.dart';
import 'package:gymtactx/product/theme/theme_scope.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/language/social_strings.dart';
import 'fixtures.dart';

void main() {
  const strings = AppStrings();
  final user = AppSession.shared;
  late ThemeController theme;
  setUp(() {
    user.startDemo('uye');
    theme = ThemeController();
  });
  tearDown(() {
    user.end();
    theme.dispose();
  });
  Future<void> mount(WidgetTester t, Widget page) async {
    await t.pumpWidget(
      ThemeScope(
        controller: theme,
        child: MaterialApp(theme: theme.themeData, home: page),
      ),
    );
    await t.pumpAndSettle();
    expect(t.takeException(), isNull);
  }

  testWidgets('personal summary exports without gym and clears after logout', (
    t,
  ) async {
    user.startVerified((accountId: 'verified', gymId: '', memberId: ''));
    final w = done(DateTime.now());
    user.workoutHistory.saveCompleted(w);
    await mount(t, WorkoutSummaryPage(session: w, isHistoryView: true));
    await t.tap(find.byTooltip(strings.sxshare));
    await t.pumpAndSettle();
    expect(find.text(strings.appName), findsOneWidget);
    expect(find.text(strings.sxdemoHint), findsNothing);
    user.end();
    await t.pumpAndSettle();
    expect(find.text(strings.appName), findsNothing);
    expect(find.text(strings.sxdenied), findsOneWidget);
  });

  testWidgets(
    'calendar renders a single accepted slot and removes cancellation',
    (t) async {
      final a = TogetherService.demo(user);
      final start = DateTime.now().add(const Duration(seconds: 3));
      final event = (await a.create(meeting(start), guests: {coach})).event;
      await mount(t, const CalendarPage());
      expect(find.text(event.plan.title), findsOneWidget);
      await a.apply(event, const CancelTogether());
      await t.pumpAndSettle();
      expect(find.text(event.plan.title), findsNothing);
    },
  );

  testWidgets('notification and achievement shortcuts open scoped pages', (
    t,
  ) async {
    await mount(t, const NotificationsPage());
    await t.tap(find.byTooltip('Social Hub'));
    await t.pumpAndSettle();
    expect(find.byType(SocialHubPage), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await mount(t, const AchievementsPage());
    await t.tap(find.byTooltip('Gym Story'));
    await t.pumpAndSettle();
    expect(find.text(strings.sxpick), findsOneWidget);
  });

  testWidgets('profile and settings keep long names and privacy entry', (
    t,
  ) async {
    await mount(t, const ProfilePage());
    await t.tap(find.byTooltip(strings.settings));
    await t.pumpAndSettle();
    expect(find.byType(SettingsPage), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(320, 700);
    addTearDown(t.view.reset);
    await mount(
      t,
      SettingsPage(
        profile: UserProfile(
          username: 'uzunKullaniciAdi' * 5,
          firstName: 'Ad' * 30,
          lastName: 'Soyad' * 20,
          achievements: const [],
        ),
      ),
    );
    await t.ensureVisible(find.text('Sosyal gizlilik'));
    await t.pumpAndSettle();
    await t.tap(find.text('Sosyal gizlilik'));
    await t.pumpAndSettle();
    expect(find.byType(SwitchListTile), findsWidgets);
  });

  testWidgets('statistics demo records never produce invented personal cards', (
    t,
  ) async {
    await mount(
      t,
      Scaffold(body: PersonalRecordsView(onRecordSelected: (_) {})),
    );
    await t.tap(find.text(strings.sxrecordLink));
    await t.pumpAndSettle();
    expect(find.text(strings.sxnoHistory), findsOneWidget);
  });
}
