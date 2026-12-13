import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:gymtactx/features/athlete_intelligence/controller/athlete_controller.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_wellness.dart';
import 'package:gymtactx/features/athlete_intelligence/data/coach_athlete_demo_repository.dart';
import 'package:gymtactx/features/athlete_intelligence/view/athlete_intelligence_page.dart';
import 'package:gymtactx/features/athlete_intelligence/view/athlete_performance_pages.dart';
import 'package:gymtactx/features/athlete_intelligence/view/athlete_forecast_pages.dart';
import 'package:gymtactx/features/athlete_intelligence/view/athlete_recovery_pages.dart';
import 'package:gymtactx/features/athlete_intelligence/view/coach_athlete_intelligence_page.dart';
import 'package:gymtactx/features/athlete_intelligence/widget/athlete_chart.dart';
import 'package:gymtactx/features/athlete_intelligence/widget/athlete_widgets.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/auth/data/demo_account.dart';
import 'package:gymtactx/features/statistics/view/statistics_page.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/model/workout_exercise.dart';
import 'package:gymtactx/features/workout/model/workout_set.dart';
import 'package:gymtactx/product/theme/app_theme.dart';
import 'package:gymtactx/product/theme/app_theme_type.dart';
import 'package:gymtactx/main.dart';

void main() {
  final bench = ExerciseCatalog.benchPress;
  WorkoutSession workout(int age) => WorkoutSession(
    id: 'workout$age',
    title: bench.name,
    type: WorkoutSessionType.free,
    status: WorkoutSessionStatus.completed,
    exercises: [
      WorkoutExercise(
        exercise: bench,
        recommendedSetCount: 1,
        recommendedRepetitions: 5,
        recommendedWeight: 80,
        sets: [
          WorkoutSet(
            isCompleted: true,
            weight: 80 - age.toDouble(),
            repetitions: 5,
          ),
        ],
      ),
    ],
  )..finishedAt = DateTime.now().subtract(Duration(days: age * 4 + 1));
  AppSession session({int count = 12}) {
    final s = AppSession();
    for (var i = count - 1; i >= 0; i--) {
      s.workoutHistory.saveCompleted(workout(i));
    }
    addTearDown(s.dispose);
    return s;
  }

  AthleteController controller() {
    final c = AthleteController.member(session());
    addTearDown(c.dispose);
    return c;
  }

  Future<void> show(
    WidgetTester t,
    Widget page, {
    AppThemeType theme = AppThemeType.neonLime,
  }) async {
    await t.pumpWidget(
      MaterialApp(theme: AppTheme.getTheme(theme), home: page),
    );
    await t.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder finder) async {
    await t.ensureVisible(finder.first);
    await t.pumpAndSettle();
    await t.tap(finder.first);
    await t.pumpAndSettle();
  }

  final now = DateTime.utc(2026, 6, 30, 12);
  WorkoutSession dated(int age) =>
      workout(age)..finishedAt = now.subtract(Duration(days: age * 4));

  testWidgets('Retry, empty history, live chart and theme switch', (t) async {
    final s = session(count: 0);
    var offline = true;
    final c = AthleteController.member(
      s,
      clock: () {
        if (offline) throw StateError('Unavailable');
        return now;
      },
    );
    addTearDown(c.dispose);
    final page = AthleteStrengthAnalysisPage(c, exerciseId: bench.id);
    await show(t, page);
    expect(find.text(labels.aiError), findsOneWidget);
    offline = false;
    await tap(t, find.text(labels.coachDashboardRetry));
    List points() => t.widget<AthleteChart>(find.byType(AthleteChart)).points;
    expect(points(), isEmpty);
    expect((await c.forecast(bench.id, 30)).forecast.projection, isNull);
    for (var i = 11; i >= 0; i--) {
      s.workoutHistory.saveCompleted(dated(i));
    }
    await t.pumpAndSettle();
    expect(points(), hasLength(12));
    expect(c.report!.muscles.total.current.sets, 7);
    expect((await c.forecast(bench.id, 30)).forecast.projection, isNotNull);
    final cached = c.chart(bench.id, 7);
    expect(cached, hasLength(2));
    expect(c.chart(bench.id, 28), hasLength(7));
    expect(c.chart(bench.id, 7), same(cached));
    for (final theme in AppThemeType.values) {
      await show(t, page, theme: theme);
      final colors = Theme.of(t.element(find.byType(AthleteChart))).colorScheme;
      double contrast(Color a, Color b) {
        final l = a.computeLuminance() + .05;
        final r = b.computeLuminance() + .05;
        return l > r ? l / r : r / l;
      }

      expect(
        contrast(colors.onSurface, colors.surface),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrast(colors.onPrimary, colors.primary),
        greaterThanOrEqualTo(4.5),
      );
      expect(points(), hasLength(12));
    }
  });

  test(
    'Goals, reports and pending results stay in their session and gym',
    () async {
      final s = session(count: 0);
      AthleteController open() {
        final c = AthleteController.member(s, clock: () => now);
        addTearDown(c.dispose);
        return c;
      }

      s.workoutHistory.saveCompleted(dated(0));
      final a = open(), b = open();
      await b.refresh();
      final original = await b.forecast(bench.id, 7);
      expect(original.goal, isNull);
      a.saveGoal(bench.id, 110);
      expect((await b.forecast(bench.id, 7)).goal!.goalKg, 110);
      a.saveReport(
        AthleteWellness(memberId: a.memberId, recordedAt: now, fatigue: 8),
      );
      await Future<void>.delayed(Duration.zero);
      expect(b.report!.fatigue.level, FatigueLevel.high);
      final pending = expectLater(b.forecast(bench.id, 30), throwsStateError);
      s.startDemo(DemoAccount.coachUsername);
      await pending;
      expect(open().active, isFalse);
      expect(() => a.chart(bench.id, 7), throwsStateError);
      expect(b.goal(bench.id), isNull);
      final repo = CoachAthleteDemoRepository(
        s,
        s.identity!.gymId,
        DemoAccount.coachId,
      );
      final member = repo.members.first;
      final demo = repo.open(member);
      addTearDown(demo.dispose);
      s.startDemo('uye');
      expect(() => repo.open(member), throwsStateError);
      expect(demo.sessions, isEmpty);
      final next = open();
      await next.refresh();
      expect(next.report!.fatigue.reports, isEmpty);
      expect(next.goal(bench.id), isNull);
      next.saveGoal(bench.id, 80);
      final identity = s.identity!;
      s.startVerified((
        accountId: identity.accountId,
        memberId: identity.memberId,
        gymId: 'another',
      ));
      expect(next.active, isFalse);
      expect(open().goal(bench.id), isNull);
    },
  );

  testWidgets(
    'Coach preview opens authorized analyses and returns to dashboard',
    (t) async {
      addTearDown(() => AppSession.shared.start(AppSession.demoIdentity));
      await t.pumpWidget(
        const GymtactXApp(coachPreview: true, demoMode: false),
      );
      await t.pumpAndSettle();
      await tap(t, find.text(labels.aiTitle));
      expect(find.byType(CoachAthleteIntelligencePage), findsOneWidget);
      await t.pageBack();
      await t.pumpAndSettle();
      expect(find.byType(CoachAnalysisLink), findsWidgets);
    },
  );

  testWidgets('Statistics entry navigates to the member overview', (t) async {
    await show(t, const StatisticsPage());
    await tap(t, find.text(labels.aiTitle));
    expect(find.byType(AthleteIntelligencePage), findsOneWidget);
    expect(find.text(labels.aiOverview), findsOneWidget);
  });
  for (final theme in AppThemeType.values) {
    testWidgets('Compact overview and strength graph under ${theme.name}', (
      t,
    ) async {
      await t.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => t.binding.setSurfaceSize(null));
      await show(t, AthleteIntelligencePage(session: session()), theme: theme);
      await tap(t, find.text(labels.aiStrength));
      expect(find.byType(LineChart), findsOneWidget);
      await tap(t, find.byTooltip(labels.aiBack));
      expect(find.text('workout1'), findsOneWidget);
      await tap(t, find.text(labels.aiDays(7)));
      expect(
        t.widget<AthleteChart>(find.byType(AthleteChart)).points.length,
        2,
      );
      await tap(t, find.text(bench.name));
      await tap(t, find.text(ExerciseCatalog.squat.name).last);
      expect(find.text(labels.aiFew), findsOneWidget);
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('Empty, single and large constant chart series', (t) async {
    for (final count in [0, 1, 10000]) {
      await show(
        t,
        Scaffold(
          body: AthleteChart([
            for (var i = 0; i < count; i++)
              (
                sessionId: 's$i',
                date: DateTime.utc(2026).add(Duration(hours: i)),
                estimateKg: 80.0,
                loadKg: 80.0,
                reps: 1,
              ),
          ]),
        ),
      );
      expect(
        find.byType(LineChart),
        count == 0 ? findsNothing : findsOneWidget,
      );
      expect(t.takeException(), isNull);
    }
  });
  testWidgets('Muscle detail and plateau observations', (t) async {
    final c = controller();
    await show(t, AthleteMuscleAnalysisPage(c));
    await tap(t, find.byType(ExpansionTile));
    expect(find.text(bench.name), findsOneWidget);
    await show(t, AthletePlateauAnalysisPage(c));
    await tap(t, find.text(bench.name));
    expect(find.byType(AthleteChart), findsOneWidget);
  });
  testWidgets('Optional wellness report and missing plan history', (t) async {
    final c = controller();
    await show(t, AthleteRecoveryAnalysisPage(c));
    await tap(t, find.text(labels.aiEnter));
    await t.enterText(find.byKey(const ValueKey('rating0')), '8');
    await tap(t, find.text(labels.save));
    expect(c.report!.fatigue.latest.fatigue!.fatigue, 8);
    expect(c.report!.fatigue.latest.energy, isNull);
    await show(t, AthleteAdherencePage(c));
    expect(find.text(labels.aiPlanMissing), findsOneWidget);
    expect(c.report!.adherence.total.attendancePercent, isNull);
  });
  testWidgets('Forecast shows a band and no prediction for short history', (
    t,
  ) async {
    final c = controller();
    await show(t, AthleteForecastPage(c));
    expect(
      t.widget<LineChart>(find.byType(LineChart)).data.betweenBarsData,
      isNotEmpty,
    );
    await tap(t, find.text(labels.aiDays(90)));
    expect(
      t.widget<LineChart>(find.byType(LineChart)).data.betweenBarsData,
      isEmpty,
    );
  });
  testWidgets('Goal creation, editing, deletion and isolation', (t) async {
    final c = controller();
    await show(t, AthleteGoalsPage(c));
    for (final v in [110, 125]) {
      await t.enterText(find.byKey(const ValueKey('goalKg')), '$v');
      await tap(t, find.text(v == 110 ? labels.aiAddGoal : labels.aiEditGoal));
      expect(c.goal(bench.id), v);
    }
    await tap(t, find.text(labels.aiDeleteGoal));
    expect(c.goal(bench.id), isNull);
  });
  testWidgets('Scenario slider compares A and B without changing workouts', (
    t,
  ) async {
    final c = controller();
    final before = c.sessions;
    await show(t, AthleteScenarioPage(c));
    final slider = find.byType(Slider).first;
    final old = t.widget<Slider>(slider).value;
    await tap(t, slider);
    expect(t.widget<Slider>(slider).value, isNot(old));
    final updated = t.widget<Slider>(slider).value;
    await tap(t, find.text(labels.aiDays(14)));
    expect(t.widget<Slider>(slider).value, updated);
    expect(find.text(labels.aiSimA), findsWidgets);
    expect(find.text(labels.aiSimB), findsWidgets);
    await tap(t, find.text(labels.aiSimB));
    expect(t.widget<Slider>(slider).value, old);
    expect(c.sessions, same(before));
  });
  testWidgets('Coach filters, searches and opens only demo details', (t) async {
    final s = session()..startDemo('antrenor');
    final repo = CoachAthleteDemoRepository(
      s,
      AppSession.demoIdentity.gymId,
      DemoAccount.coachId,
    );
    await show(t, CoachAthleteIntelligencePage(repo));
    await tap(t, find.textContaining(labels.aiStatuses[0]).first);
    await t.enterText(find.byType(TextField), 'Ahmet');
    await t.pumpAndSettle();
    expect(find.text(repo.members[1].fullName), findsNothing);
    await tap(t, find.text(repo.members.first.fullName));
    expect(find.byType(CoachAthleteDetailPage), findsOneWidget);
    expect(find.text(labels.aiDemo), findsOneWidget);
    s.end();
    await t.pumpAndSettle();
    expect(find.text(labels.aiClosed), findsOneWidget);
  });
  testWidgets(
    'Switching the member detail clears previous identity and observations',
    (t) async {
      final s = session()..startDemo('antrenor');
      final repo = CoachAthleteDemoRepository(
        s,
        AppSession.demoIdentity.gymId,
        DemoAccount.coachId,
      );
      await show(t, CoachAthleteDetailPage(repo, repo.members.first));
      expect(find.text(repo.members.first.fullName), findsOneWidget);
      await show(t, CoachAthleteDetailPage(repo, repo.members[1]));
      expect(find.text(repo.members.first.fullName), findsNothing);
      expect(find.text(repo.members[1].fullName), findsOneWidget);
      expect(find.text(labels.aiStatuses[3]), findsOneWidget);
    },
  );
  testWidgets('Compact detail screens scroll without overflow', (t) async {
    await t.binding.setSurfaceSize(const Size(320, 620));
    addTearDown(() => t.binding.setSurfaceSize(null));
    final c = controller();
    for (final page in [
      AthleteAdherencePage(c),
      AthleteMuscleAnalysisPage(c),
      AthletePlateauAnalysisPage(c),
      AthleteRecoveryAnalysisPage(c),
      AthleteGoalsPage(c),
      AthleteScenarioPage(c),
      AthleteForecastPage(c),
    ]) {
      await show(t, page, theme: AppThemeType.carbonWhite);
      await t.drag(find.byType(ListView).first, const Offset(0, -900));
      await t.pumpAndSettle();
      expect(t.takeException(), isNull);
    }
  });
  test(
    'Muscle volume includes high repetitions and cache is invalidated by new saves',
    () async {
      final s = session(count: 0);
      final high = workout(1);
      high.exercises.first.sets.first.repetitions = 15;
      s.workoutHistory.saveCompleted(high);
      final c = AthleteController.member(s);
      addTearDown(c.dispose);
      await c.refresh();
      final first = c.muscles(7);
      expect(c.muscles(7), same(first));
      expect((await first).exercises.values.single.repetitions, 15);
      expect(c.strength(bench.id, 7).hasData, isFalse);
      s.workoutHistory.saveCompleted(workout(0));
      await Future<void>.delayed(Duration.zero);
      expect((await c.muscles(7)).exercises.values.single.sets, 2);
    },
  );
  test('Member scope, logout and workout invalidation', () async {
    final s = session(count: 0);
    final c = AthleteController.member(s);
    addTearDown(c.dispose);
    await c.refresh();
    expect(c.report!.training.total.sessions, 0);
    c.saveGoal(bench.id, 120);
    final stale = c.refresh();
    s.workoutHistory.saveCompleted(workout(1));
    s.workoutHistory.saveCompleted(workout(2));
    await stale;
    await Future<void>.delayed(Duration.zero);
    expect(c.report!.training.total.sessions, 2);
    final pending = c.refresh();
    s.startVerified((accountId: 'new', memberId: 'new', gymId: 'other'));
    await pending;
    expect(c.report, isNull);
    final other = AthleteController.member(s);
    addTearDown(other.dispose);
    expect(other.goal(bench.id), isNull);
    expect(other.sessions, isEmpty);
  });
  test('Demo scope rejects member sessions and wrong gyms or coaches', () {
    final s = session();
    final gym = AppSession.demoIdentity.gymId;
    expect(
      CoachAthleteDemoRepository(s, gym, DemoAccount.coachId).members,
      isEmpty,
    );
    s.startDemo('antrenor');
    expect(
      CoachAthleteDemoRepository(s, 'other', DemoAccount.coachId).members,
      isEmpty,
    );
    expect(CoachAthleteDemoRepository(s, gym, 'other').members, isEmpty);
    final repo = CoachAthleteDemoRepository(s, gym, DemoAccount.coachId);
    final a = repo.open(repo.members.first), b = repo.open(repo.members.last);
    expect(a.sessions.first.id, isNot(b.sessions.first.id));
    expect(s.workoutHistory.sessions, isEmpty);
    a.dispose();
    b.dispose();
  });
}
