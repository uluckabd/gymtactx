import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/coach/dashboard/data/mock_coach_dashboard_repository.dart';
import 'package:gymtactx/features/coach/dashboard/view/coach_dashboard_page.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_machine_forecast_card.dart';
import 'package:gymtactx/features/machine_intelligence/controller/machine_controller.dart';
import 'package:gymtactx/features/machine_intelligence/view/machine_intelligence_page.dart';
import 'package:gymtactx/features/machine_intelligence/view/machine_forecast_page.dart';
import 'package:gymtactx/features/machine_intelligence/view/machine_maintenance_page.dart';
import 'package:gymtactx/features/machine_intelligence/view/machine_cost_page.dart';
import 'package:gymtactx/features/machine_intelligence/view/machine_detail_page.dart';
import 'package:gymtactx/features/machine_intelligence/view/machine_performance_pages.dart';
import 'package:gymtactx/features/machine_intelligence/widget/machine_bars.dart';
import 'package:gymtactx/features/machine_intelligence/widget/machine_risk_chart.dart';
import 'package:gymtactx/features/machine_intelligence/widget/machine_widgets.dart';
import 'package:gymtactx/product/theme/app_theme.dart';
import 'package:gymtactx/product/theme/app_theme_type.dart';
import 'fixtures.dart';

void main() {
  late Rig rig;
  late MachineController c;
  void init(WidgetTester tester, {bool empty = false, bool long = false}) {
    rig = Rig(machines: empty ? [] : [
      machine(name: long ? 'Çok uzun Türkçe makine açıklaması ' * 4 : 'Leg Press'),
      machine(id: 'n', name: 'Eliptik'),
    ]);
    if (!empty) {
      rig.populate();
      rig.populate(id: 'n', recent: 6);
      rig.store.seedMaintenance(service(5, cost: 540), now);
      rig.store.seedMaintenance(service(-4, planned: true), now);
    }
    c = MachineController(rig.store, rig.faults, now);
    addTearDown(() {
      c.dispose(); rig.dispose();
      tester.view.resetDevicePixelRatio(); tester.view.resetPhysicalSize();
    });
  }

  Future<void> mount(WidgetTester tester, Widget child, {double width = 390,
      double height = 850, double scale = 1, AppThemeType theme = AppThemeType.neonLime}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = Size(width, height);
    await tester.pumpWidget(MaterialApp(theme: AppTheme.getTheme(theme),
        builder: (context, page) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true,
                textScaler: TextScaler.linear(scale)), child: page!),
        home: child));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester t, Finder finder) async {
    await t.ensureVisible(finder.first);
    await t.pumpAndSettle();
    await t.tap(finder.first);
    await t.pumpAndSettle();
  }

  testWidgets('coach dashboard uses physical selection, live chart and navigation', (t) async {
    init(t);
    await mount(t, CoachDashboardPage(gymId: gym, coachId: 'coach_001',
        repository: MockCoachDashboardRepository(), machineRepository: rig.inventory,
        isDemo: true, faultStore: rig.faults, intelligence: c), height: 6000);
    expect(find.byType(CoachMachineForecastCard), findsOneWidget);
    expect(find.byType(MachineDashboardCard), findsOneWidget);
    final chart = find.byType(MachineRiskChart);
    expect(t.widget<MachineRiskChart>(chart).forecast, same(c.find('m')!.forecast));
    await tap(t, find.descendant(of: find.byType(MachineDashboardCard),
        matching: find.byType(DropdownButton<String>)));
    await t.tap(find.text(mi.miPair('Eliptik', 'n')).last);
    await t.pumpAndSettle();
    expect(c.selected.value, 'n');
    final forecast = c.find('n')!.forecast;
    expect(t.widget<MachineRiskChart>(chart).forecast, same(forecast));
    for (final d in [15, 30, 7]) {
      await tap(t, find.descendant(of: chart, matching: find.text(mi.miDays(d))));
      expect(find.descendant(of: chart, matching: find.text(
          number(forecast.series.values.first[d - 1].score!.value))), findsWidgets);
    }
    await tap(t, find.text(mi.miDetails));
    expect(find.byType(MachineIntelligencePage), findsOneWidget);
    await t.enterText(find.byType(TextField), 'Eliptik');
    await t.pumpAndSettle();
    await tap(t, find.widgetWithText(ChoiceChip, mi.gymMachineFaulty));
    expect(find.text(mi.miNoMatch), findsOneWidget);
    await tap(t, find.text(mi.miFilters.first));
    await tap(t, find.text(mi.miPair('Eliptik', 'n')));
    expect(find.byType(MachineDetailPage), findsOneWidget);
    expect(t.takeException(), isNull);
  });

  for (final theme in AppThemeType.values) {
    testWidgets('responsive risk and labels ${theme.name}', (t) async {
      init(t, long: true);
      await mount(t, MachineForecastPage(c, 'm'), theme: theme,
          width: [320.0, 390.0, 430.0, 320.0][theme.index], scale: 1.5);
      await t.scrollUntilVisible(find.byType(RiskBadge), 220,
          scrollable: find.byType(Scrollable).first);
      expect(find.byType(RiskBadge), findsOneWidget);
      expect(find.text(mi.miWarning), findsOneWidget);
      expect(find.byType(MachineRiskChart), findsOneWidget);
      final badge = t.widget<Text>(find.descendant(of: find.byType(RiskBadge),
          matching: find.text(mi.miLevels[c.find('m')!.risk.score.level.index])));
      final foreground = badge.style!.color!.computeLuminance();
      final background = AppTheme.getTheme(theme).colorScheme.surface.computeLuminance();
      expect((math.max(foreground, background) + 0.05) /
          (math.min(foreground, background) + 0.05), greaterThanOrEqualTo(4.5));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('simulation sliders are isolated from maintenance, costs, inventory', (t) async {
    init(t);
    await mount(t, MachineForecastPage(c, 'm'), height: 3400);
    await tap(t, find.text(mi.miSim));
    final before = c.history('m');
    for (final slider in find.byType(Slider).evaluate().toList()) {
      await t.drag(find.byWidget(slider.widget), const Offset(50, 0));
      await t.pumpAndSettle();
    }
    expect(find.text(mi.miHypothetical), findsOneWidget);
    expect(c.history('m'), same(before));
    expect(rig.inventory.getMachine('m')!.status, active);
    await t.pageBack(); await t.pumpAndSettle();
    await mount(t, MachineCostPage(c, 'm'), height: 3000);
    expect(find.text(mi.miMoney(540, 'TRY')), findsWidgets);
    await mount(t, MachineMaintenancePage(c, 'm'), height: 3000);
    await tap(t, find.text(mi.miNew));
    expect(find.byType(TextField), findsWidgets);
    await tap(t, find.text(mi.save));
    expect((await rig.load()).maintenanceRecords, hasLength(3));
    expect(t.takeException(), isNull);
  });

  testWidgets('empty inventory and scope expiry', (t) async {
    init(t, empty: true);
    await mount(t, MachineIntelligencePage(c));
    expect(find.text(mi.gymInventoryEmpty), findsOneWidget);
    rig.live = false;
    await mount(t, MachineIntelligencePage(c));
    expect(find.text(mi.miClosed), findsOneWidget);
  });

  testWidgets('small phone usage and fault charts match scoped service data', (t) async {
    init(t);
    await mount(t, MachineUsagePage(c, 'm'), width: 320, scale: 1.35);
    for (final days in [7, 15, 30, 90]) {
      await tap(t, find.widgetWithText(ChoiceChip, mi.miDays(days)));
      final usage = c.usage(c.find('m')!, days);
      expect(find.text(duration(usage.totalUsage)), findsWidgets);
      final bars = t.widget<MachineBars>(find.byType(MachineBars).first);
      expect(bars.data, hasLength(usage.daily.length));
      expect(bars.data.first.$2, 2);
    }
    await mount(t, MachineFaultAnalysisPage(c, 'm'), width: 320, scale: 1.35);
    expect(find.text(mi.miMonthlyFaults), findsOneWidget);
    expect(find.text(mi.miMtbf), findsNothing);
    expect(t.takeException(), isNull);
  });

  testWidgets('tap chart, toggle scenarios and switch periods rapidly', (t) async {
    init(t);
    await mount(t, MachineForecastPage(c, 'm'), height: 3500);
    final gestures = find.descendant(of: find.byType(MachineRiskChart),
        matching: find.byWidgetPredicate((w) =>
            w is GestureDetector && w.onHorizontalDragUpdate != null));
    final bounds = t.getRect(gestures.first);
    await t.tapAt(Offset(bounds.right - 1, bounds.center.dy));
    await t.pumpAndSettle();
    expect(find.text(date(ago(-7))), findsAtLeastNWidgets(2));
    await tap(t, find.widgetWithText(FilterChip, mi.miScenario[1]));
    expect(find.text(mi.miScenario[1]), findsAtLeastNWidgets(2));
    for (final d in [30, 7, 15]) {
      await t.tap(find.widgetWithText(ChoiceChip, mi.miDays(d)));
      await t.pump();
    }
    await t.pumpAndSettle();
    expect(find.text(date(ago(-15))), findsWidgets);
    expect(t.takeException(), isNull);
  });
}
