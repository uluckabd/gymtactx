import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/coach/dashboard/view/coach_dashboard_page.dart';
import 'package:gymtactx/features/coach/main/view/coach_main_page.dart';
import 'package:gymtactx/features/coach/main/view/coach_members_page.dart';
import 'package:gymtactx/features/coach/programs/view/coach_programs_page.dart';
import 'package:gymtactx/features/coach/main/model/coach_navigation_tab.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_live_machine_usage_card.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_machine_forecast_card.dart';
import 'package:gymtactx/features/coach_ai_assistant/controller/coach_assistant_controller.dart';
import 'package:gymtactx/features/coach_ai_assistant/data/assistant_provider.dart';
import 'package:gymtactx/features/coach_ai_assistant/model/assistant_chat.dart';
import 'package:gymtactx/features/coach_ai_assistant/view/assistant_chat_page.dart';
import 'package:gymtactx/features/coach_ai_assistant/view/coach_assistant_page.dart';
import 'package:gymtactx/features/coach_ai_assistant/widget/assistant_response_card.dart';
import 'package:gymtactx/features/coach_ai_assistant/widget/assistant_widgets.dart';
import 'package:gymtactx/features/coach_ai_assistant/widget/coach_assistant_card.dart';
import 'package:gymtactx/features/home/widget/gym_occupancy_card.dart';
import 'package:gymtactx/features/home/widget/gym_occupancy_forecast_card.dart';
import 'package:gymtactx/features/machine_intelligence/view/machine_detail_page.dart';
import 'package:gymtactx/features/machine_intelligence/widget/machine_bars.dart';
import 'package:gymtactx/product/theme/app_theme.dart';
import 'package:gymtactx/product/theme/app_theme_type.dart';
import 'fixture.dart';

class _Delayed implements AssistantProvider {
  final gate = Completer<AssistantExplanation>();
  int calls = 0;
  @override
  Future<AssistantExplanation> explain(AssistantSummaryInput input) =>
      ++calls == 1 ? gate.future : const RuleBasedAssistantProvider().explain(input);
}

Future<void> mount(WidgetTester t, Widget page, {AppThemeType theme = AppThemeType.neonLime,
    double width = 390, double scale = 1}) async {
  t.view.devicePixelRatio = 1;
  t.view.physicalSize = Size(width, 820);
  addTearDown(() {
    t.view.resetPhysicalSize();
    t.view.resetDevicePixelRatio();
    t.view.resetViewInsets();
  });
  await t.pumpWidget(MaterialApp(theme: AppTheme.getTheme(theme),
    builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(
        disableAnimations: true, textScaler: TextScaler.linear(scale)), child: child!),
    home: page));
  await t.pumpAndSettle();
}

CoachAssistantController make(Fixture f, {AssistantProvider provider = const RuleBasedAssistantProvider()}) {
  final controller = CoachAssistantController.create(gym, DemoAccount.coachId,
      f.dashboard, f.controller, provider: provider)!;
  addTearDown(controller.dispose);
  return controller;
}

void main() {
  testWidgets('coach navigation preserves dashboard and assistant across tabs', (t) async {
    AppSession.shared.startDemo(DemoAccount.coachUsername);
    addTearDown(AppSession.shared.end);
    await mount(t, const CoachMainPage(gymId: gym, coachId: DemoAccount.coachId));
    final c = t.widget<CoachAssistantCard>(find.byType(CoachAssistantCard)).controller;
    for (final step in [
      (CoachNavigationTab.members, CoachMembersPage),
      (CoachNavigationTab.programs, CoachProgramsPage),
      (CoachNavigationTab.home, CoachDashboardPage),
    ]) {
      await t.tap(find.byIcon(step.$1.icon).last);
      await t.pumpAndSettle();
      expect(find.byType(step.$2), findsOneWidget);
    }
    expect(t.widget<CoachAssistantCard>(find.byType(CoachAssistantCard)).controller, same(c));
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump();
    expect(c.active, isFalse);
  });

  testWidgets('provider timeout releases queue and allows retry', (t) async {
    final p = _Delayed();
    final c = make(Fixture(), provider: p);
    await mount(t, AssistantChatPage(c));
    c.send('Salon doluluğu');
    await t.pump();
    await t.pump(const Duration(seconds: 16));
    await t.pumpAndSettle();
    expect(c.conversation.value.retry, 'Salon doluluğu');
    await t.tap(find.text(ca.coachDashboardRetry));
    await t.pumpAndSettle();
    expect(c.conversation.value.messages.last.status, ChatStatus.answered);
  });
  testWidgets('real dashboard keeps people, machine usage and both forecast cards populated', (t) async {
    final f = Fixture();
    await mount(t, CoachDashboardPage(gymId: gym, coachId: DemoAccount.coachId,
        repository: f.dashboard, machineRepository: f.rig.inventory,
        faultStore: f.rig.faults, intelligence: f.controller, isDemo: true));
    expect(find.byType(CoachAssistantCard), findsOneWidget);
    expect(find.text(ca.caAsk), findsOneWidget);
    await t.ensureVisible(find.text(ca.caOpen));
    await t.tap(find.text(ca.caOpen));
    await t.pumpAndSettle();
    expect(find.byType(CoachAssistantPage), findsOneWidget);
    expect(find.text(ca.caBrief), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    Future<T> read<T extends Widget>() async {
      final target = find.byType(T);
      await t.scrollUntilVisible(target, 180, scrollable: find.byType(Scrollable).first);
      await t.pumpAndSettle();
      return t.widget<T>(target);
    }
    expect((await read<GymOccupancyCard>()).occupancy!.currentPeople, 68);
    expect((await read<GymOccupancyForecastCard>()).forecasts, hasLength(7));
    expect((await read<CoachLiveMachineUsageCard>()).equipment, hasLength(2));
    expect((await read<CoachMachineForecastCard>()).forecasts.single.weeklyForecasts, hasLength(7));
    expect(t.takeException(), isNull);
  });

  for (final theme in AppThemeType.values) {
    testWidgets('chat, chart, keyboard, reset and responsive layout ${theme.name}', (t) async {
      final c = make(Fixture());
      await mount(t, AssistantChatPage(c), theme: theme,
          width: theme.index.isEven ? 320 : 430, scale: 1.5);
      expect(find.text(ca.caQuestions), findsOneWidget);
      t.view.viewInsets = const FakeViewPadding(bottom: 300);
      await t.enterText(find.byType(TextFormField), 'uzun metin ' * 38);
      await t.pumpAndSettle();
      expect(t.getBottomLeft(find.byType(TextFormField)).dy, lessThanOrEqualTo(520));
      await t.enterText(find.byType(TextFormField), ca.caPrompts[4]);
      await t.tap(find.byTooltip(ca.caSend));
      await t.pumpAndSettle();
      expect(c.conversation.value.messages.last.status, ChatStatus.answered);
      expect(find.byType(AssistantResponseCard), findsOneWidget);
      expect(find.byType(MachineBars), findsOneWidget);
      await t.tap(find.byTooltip(ca.caNew));
      await t.pumpAndSettle();
      expect(c.conversation.value.messages, isEmpty);
      expect(find.byType(AssistantResponseCard), findsNothing);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('loading, retry and detail route', (t) async {
    final provider = _Delayed();
    final c = make(Fixture(), provider: provider);
    await mount(t, AssistantChatPage(c));
    c.send('Leg Press durumu');
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text(ca.caThinking), findsOneWidget);
    expect(provider.calls, 1);
    provider.gate.completeError(StateError('offline'));
    await t.pumpAndSettle();
    await t.tap(find.text(ca.coachDashboardRetry));
    await t.pumpAndSettle();
    expect(provider.calls, 2);
    await t.ensureVisible(find.text(ca.miDetails));
    await t.tap(find.text(ca.miDetails));
    await t.pumpAndSettle();
    expect(find.byType(MachineDetailPage), findsOneWidget);
  });

  testWidgets('reset cancels old conversation and logout hides responses', (t) async {
    final p = _Delayed();
    final c = make(Fixture(), provider: p);
    await mount(t, AssistantChatPage(c));
    c.send('Salon doluluğu');
    await t.pump();
    expect(p.calls, 1);
    c.resetChat();
    c.send('TR-003 risk tahmini');
    await t.pumpAndSettle();
    p.gate.complete((intent: ChatIntent.occupancy, modelVersion: 'late'));
    await t.pumpAndSettle();
    expect(c.conversation.value.messages, hasLength(2));
    expect(c.conversation.value.messages.last.status, ChatStatus.insufficient);
    expect(find.byType(MachineBars), findsNothing);
    AppSession.shared.end();
    await t.pumpAndSettle();
    expect(find.text(ca.aiClosed), findsOneWidget);
    expect(c.conversation.value.messages, isEmpty);
  });
}
