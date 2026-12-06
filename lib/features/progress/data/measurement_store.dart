import 'package:flutter/foundation.dart';

import '../model/body_measurement.dart';

class MeasurementStore {
  final _byType = {
    for (final type in MeasurementType.values)
      type: ValueNotifier<List<BodyMeasurement>>(const []),
  };

  ValueListenable<List<BodyMeasurement>> measurements(MeasurementType type) =>
      _byType[type]!;

  void save(BodyMeasurement measurement) {
    final notifier = _byType[measurement.type]!;
    final date = measurement.date;
    final next = [...notifier.value]
      ..removeWhere(
        (item) =>
            item.date.year == date.year &&
            item.date.month == date.month &&
            item.date.day == date.day,
      )
      ..add(measurement)
      ..sort((first, second) => first.date.compareTo(second.date));
    notifier.value = List.unmodifiable(next);
  }

  void dispose() {
    for (final notifier in _byType.values) {
      notifier.dispose();
    }
  }
}
