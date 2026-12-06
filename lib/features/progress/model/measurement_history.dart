import 'dart:math' as math;

import 'body_measurement.dart';

enum MeasurementPeriod { threeMonths, sixMonths, all }

class MeasurementHistory {
  MeasurementHistory(Iterable<BodyMeasurement> measurements)
    : measurements = List.unmodifiable(measurements);

  final List<BodyMeasurement> measurements;

  List<BodyMeasurement> forPeriod(MeasurementPeriod period, DateTime now) {
    if (period == MeasurementPeriod.all) return measurements;
    final int monthCount = period == MeasurementPeriod.threeMonths ? 3 : 6;

    final DateTime targetMonth = DateTime(now.year, now.month - monthCount, 1);

    final int lastDayOfMonth = DateTime(
      targetMonth.year,
      targetMonth.month + 1,
      0,
    ).day;

    final DateTime startDate = DateTime(
      targetMonth.year,
      targetMonth.month,
      math.min(now.day, lastDayOfMonth),
    );

    return List.unmodifiable(
      measurements.where((measurement) {
        return !measurement.date.isBefore(startDate);
      }),
    );
  }

  List<MonthlyChange> monthlyChanges() {
    final Map<DateTime, BodyMeasurement> monthlyData = {};

    for (final measurement in measurements) {
      final DateTime month = DateTime(
        measurement.date.year,
        measurement.date.month,
      );

      monthlyData[month] = measurement;
    }

    final monthlyMeasurements = monthlyData.values.toList();

    final List<MonthlyChange> changes = [];

    for (int index = 1; index < monthlyMeasurements.length; index++) {
      final BodyMeasurement previous = monthlyMeasurements[index - 1];

      final BodyMeasurement current = monthlyMeasurements[index];

      changes.add(MonthlyChange(previous: previous, current: current));
    }

    return List.unmodifiable(changes.reversed);
  }
}

class MonthlyChange {
  const MonthlyChange({required this.previous, required this.current});

  final BodyMeasurement previous;
  final BodyMeasurement current;
}

int measurementDaysBetween(DateTime first, DateTime last) {
  final DateTime start = DateTime.utc(first.year, first.month, first.day);

  final DateTime end = DateTime.utc(last.year, last.month, last.day);

  return end.difference(start).inDays;
}
