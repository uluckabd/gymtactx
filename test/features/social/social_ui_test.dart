import 'package:flutter/material.dart';
import 'package:gymtactx/features/social/view/social_hub_page.dart';
import 'package:gymtactx/features/social/model/gym_story.dart';
import 'package:gymtactx/product/theme/app_theme_type.dart';
import 'package:gymtactx/product/theme/app_theme.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/language/social_strings.dart';
import 'fixtures.dart';

const labels = AppStrings();
final session = AppSession.shared;

Future<void> show(
  WidgetTester t,
  SocialArea area, {
  AppThemeType theme = AppThemeType.neonLime,
  StoryRequest? request,
  double scale = 1.45,
  bool compact = false,
}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = const Size(320, 700);
  addTearDown(t.view.reset);
  final page = SocialHubPage(
    key: UniqueKey(),
    area: area,
    source: request,
    compact: compact,
  );
  await t.pumpWidget(
    MaterialApp(
      theme: AppTheme.getTheme(theme),
      builder: (c, child) => MediaQuery(
        data: MediaQuery.of(c).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: compact ? Scaffold(body: ListView(children: [page])) : page,
    ),
  );
  await t.pumpAndSettle();
  expect(t.takeException(), isNull);
}

Future<void> close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox.shrink());
  session.end();
  await t.pump();
}

void main() {
  for (final theme in AppThemeType.values) {
    testWidgets('hub and feed on narrow screen with large fonts $theme', (
      t,
    ) async {
      session.startDemo('antrenor');
      await show(t, SocialArea.hub, theme: theme);
      expect(find.text('Social Hub'), findsOneWidget);
      await t.drag(find.byType(ListView).first, const Offset(0, -480));
      await t.pumpAndSettle();
      await show(t, SocialArea.feed, theme: theme);
      expect(find.textContaining('Ahmet'), findsWidgets);
      await close(t);
    });
    testWidgets('story format and theme $theme', (t) async {
      session.startDemo('uye');
      final w = done(DateTime.now());
      session.workoutHistory.saveCompleted(w);
      await show(
        t,
        SocialArea.story,
        theme: theme,
        request: (kind: StoryKind.workout, id: w.id, recordId: null),
      );
      expect(find.text(labels.appName), findsOneWidget);
      await t.ensureVisible(find.text('1:1 Gönderi'));
      await t.pumpAndSettle();
      await t.tap(find.text('1:1 Gönderi'));
      await t.pumpAndSettle();
      expect(
        t
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, '1:1 Gönderi'))
            .selected,
        isTrue,
      );
      await close(t);
    });
  }

  testWidgets('friend search keyboard, incoming request and second screen', (
    t,
  ) async {
    session.startDemo('uye');
    await show(t, SocialArea.friends);
    expect(find.text(labels.sxaccept), findsOneWidget);
    await t.tap(find.text(labels.sxaccept));
    await t.pumpAndSettle();
    expect(find.text(labels.sxnoRequests), findsOneWidget);
    t.view.viewInsets = const FakeViewPadding(bottom: 260);
    await t.enterText(find.byType(TextField), 'no-user-found');
    await t.pump(const Duration(milliseconds: 350));
    await t.pumpAndSettle();
    expect(find.text(labels.sxnoMatch), findsOneWidget);
    t.view.resetViewInsets();
    await show(t, SocialArea.hub);
    expect(find.textContaining('2 · Arkadaş'), findsOneWidget);
    await close(t);
  });

  testWidgets('together modal, keyboard and long workout name', (t) async {
    session.startDemo('uye');
    await show(t, SocialArea.together);
    await t.tap(find.text(labels.sxplan));
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, 'Uzun antrenman adı ' * 3);
    t.view.viewInsets = const FakeViewPadding(bottom: 300);
    await t.pumpAndSettle();
    expect(find.byType(CheckboxListTile), findsWidgets);
    expect(t.takeException(), isNull);
    await close(t);
  });

  testWidgets('battle and bingo task sheet uses real invitation', (t) async {
    session.startDemo('antrenor');
    final api = BattleService.demo(session);
    final board = BingoBoard(
      columns: 2,
      tasks: const [
        BingoTask.planned,
        BingoTask.logged,
        BingoTask.programGoal,
        BingoTask.together,
      ],
    );
    await api.create(challenge(BattleKind.bingo, board: board), {
      member,
      'user_003',
    });
    await show(t, SocialArea.battle);
    final cell = find.text('Planlı antrenman');
    await t.scrollUntilVisible(cell, 200);
    await t.ensureVisible(cell);
    await t.pumpAndSettle();
    await t.tap(cell);
    await t.pumpAndSettle();
    expect(find.text(labels.sxwaiting), findsOneWidget);
    await close(t);
  });

  testWidgets('invite, privacy switch and session invalidation', (t) async {
    session.startDemo('uye');
    await show(t, SocialArea.invite);
    await t.tap(find.text(labels.sxinvite));
    await t.pumpAndSettle();
    expect(find.byType(SelectableText), findsOneWidget);
    await show(t, SocialArea.privacy);
    final toggle = find.byType(SwitchListTile).first;
    final before = t.widget<SwitchListTile>(toggle).value;
    await t.tap(toggle);
    await t.pumpAndSettle();
    expect(t.widget<SwitchListTile>(toggle).value, !before);
    session.end();
    await t.pumpAndSettle();
    expect(find.text(labels.sxdenied), findsOneWidget);
    await close(t);
  });

  testWidgets('empty records and compact home', (t) async {
    session.startDemo('uye');
    await show(t, SocialArea.story);
    expect(find.text(labels.sxnoHistory), findsOneWidget);
    await show(t, SocialArea.hub, compact: true);
    expect(find.text('Social Hub'), findsOneWidget);
    await close(t);
  });
}
