import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/coach/dashboard/data/mock_coach_dashboard_repository.dart';
import 'package:gymtactx/features/coach/dashboard/view/coach_dashboard_page.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_live_machine_usage_card.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_machine_forecast_card.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_machine_hourly_chart.dart';
import 'package:gymtactx/features/coach/gym/view/coach_gym_page.dart';
import 'package:gymtactx/features/gym_inventory/data/gym_machine_repository.dart';
import 'package:gymtactx/features/gym_inventory/model/gym_machine.dart';
import 'package:gymtactx/features/gym_inventory/widget/gym_machine_status.dart';
import 'package:gymtactx/features/home/data/home_mock_data.dart';
import 'package:gymtactx/product/language/app_strings.dart';

void main() {
  testWidgets('Coach inventory and usage follow the same gym repository', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 2400);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    const strings = AppStrings();
    const gymId = HomeMockData.demoGymId;
    const machineName = 'Test Bench';
    final inventory = GymMachineRepository(gymId: gymId);
    addTearDown(inventory.dispose);
    final dashboard = MockCoachDashboardRepository();

    GymMachine machine(
      GymMachineStatus status, {
      String id = 'test_bench',
      String name = machineName,
    }) => GymMachine(
      id: id,
      gymId: gymId,
      name: name,
      code: 'TB-01',
      area: 'Strength',
      updatedAt: DateTime(2026),
      status: status,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: CoachGymPage(
          gymId: gymId,
          coachId: 'coach_001',
          machineRepository: inventory,
          loadDashboard: (id) => dashboard.fetchDashboard(gymId: id),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(strings.gymInventoryEmpty), findsOneWidget);

    expect(inventory.addMachine(machine(GymMachineStatus.active)), isTrue);
    await tester.pumpAndSettle();
    expect(find.text(machineName), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        home: CoachDashboardPage(
          gymId: gymId,
          coachId: 'coach_001',
          repository: dashboard,
          machineRepository: inventory,
          isDemo: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final liveCard = find.byType(CoachLiveMachineUsageCard);
    final forecastCard = find.byType(CoachMachineForecastCard);
    final chart = find.byType(CoachMachineHourlyChart);
    expect(
      tester.widget<CoachMachineHourlyChart>(chart).forecast.machineName,
      machineName,
    );

    expect(inventory.updateMachine(machine(GymMachineStatus.faulty)), isTrue);
    await tester.pumpAndSettle();
    final equipment = tester
        .widget<CoachLiveMachineUsageCard>(liveCard)
        .equipment
        .single;
    expect(equipment.operationalCount, 0);
    expect(equipment.occupiedCount, 0);
    expect(equipment.availableCount, 0);
    expect(
      tester.widget<CoachMachineForecastCard>(forecastCard).forecasts,
      isEmpty,
    );
    expect(find.text(machineName), findsOneWidget);
    expect(chart, findsNothing);

    expect(inventory.updateMachine(machine(GymMachineStatus.active)), isTrue);
    await tester.pumpAndSettle();
    final hourSelector = find.byKey(const ValueKey('coachForecastHour'));
    expect(hourSelector, findsOneWidget);

    expect(
      inventory.addMachine(
        machine(GymMachineStatus.active, id: 'bike', name: 'Bike'),
      ),
      isTrue,
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<CoachMachineHourlyChart>(chart).forecast.machineName,
      machineName,
    );
    expect(inventory.removeMachine('test_bench'), isTrue);
    await tester.pumpAndSettle();
    expect(
      tester.widget<CoachMachineHourlyChart>(chart).forecast.machineId,
      'bike',
    );

    expect(inventory.removeMachine('bike'), isTrue);
    await tester.pumpAndSettle();
    expect(find.text(strings.noEquipmentUsage), findsOneWidget);
    expect(hourSelector, findsNothing);
    expect(chart, findsNothing);
    expect(find.text(machineName), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
