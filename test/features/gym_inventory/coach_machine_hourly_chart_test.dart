import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/coach/dashboard/model/coach_machine_forecast.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_machine_forecast_card.dart';
import 'package:gymtactx/product/language/app_strings.dart';

void main() {
  testWidgets('Hourly chart follows machine and day and shows tapped values', (
    tester,
  ) async {
    const strings = AppStrings();
    final bench = CoachMachineForecast(
      machineId: 'bench',
      machineName: 'Bench Press',
      weeklyForecasts: {
        DateTime.monday: {'18:00': 90, '08:00': 10, '12:00': 50},
        DateTime.tuesday: {'08:00': 25},
      },
    );
    final bike = CoachMachineForecast(
      machineId: 'bike',
      machineName: 'Bike',
      weeklyForecasts: {
        DateTime.monday: {'08:00': 20, '12:00': 70},
        DateTime.tuesday: {'08:00': 35},
      },
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: CoachMachineForecastCard(forecasts: [bench, bike]),
          ),
        ),
      ),
    );

    final chart = find.byType(LineChart);
    LineChartData chartData() => tester.widget<LineChart>(chart).data;
    List<double> percentages() => [
      for (final spot in chartData().lineBarsData.single.spots) spot.y,
    ];

    await tester.tap(find.text(strings.coachForecastWeekdays[0]));
    await tester.pumpAndSettle();
    expect(percentages(), [10, 50, 90]);
    expect(chartData().minY, 0);
    expect(chartData().maxY, 100);

    final bounds = tester.getRect(chart);
    await tester.tapAt(bounds.center + const Offset(20, -14));
    await tester.pumpAndSettle();
    final touched = chartData().showingTooltipIndicators.single.showingSpots;
    final tooltip = chartData().lineTouchData.touchTooltipData.getTooltipItems(
      touched,
    );
    expect(tooltip.single?.text, strings.forecastTooltip('12:00', 50, null));

    final machineSelector = find.byKey(const ValueKey('coachForecastMachine'));
    await tester.tap(machineSelector);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bike').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<DropdownButton<String>>(machineSelector).value,
      'bike',
    );
    expect(percentages(), [20, 70]);
    expect(chartData().showingTooltipIndicators, isEmpty);

    await tester.tap(find.text(strings.coachForecastWeekdays[1]));
    await tester.pumpAndSettle();
    expect(percentages(), [35]);

    await tester.tap(find.text(strings.coachForecastWeekdays[2]));
    await tester.pumpAndSettle();
    expect(chart, findsNothing);
    expect(
      tester.widget<DropdownButton<String>>(machineSelector).value,
      'bike',
    );
  });
}
