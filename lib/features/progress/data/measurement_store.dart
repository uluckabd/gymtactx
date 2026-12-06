import 'dart:async';

import 'package:gymtactx/product/state/save_operation.dart';
import 'package:flutter/foundation.dart';

import '../model/body_measurement.dart';

class MeasurementStore {
  MeasurementStore({FutureOr<void> Function(BodyMeasurement)? persist})
    : _persist = persist;

  final FutureOr<void> Function(BodyMeasurement)? _persist;
  final _save = SaveOperation<BodyMeasurement>();

  Future<SaveResult> saveAsync(
    BodyMeasurement measurement, {
    required bool Function() isCurrent,
  }) => _save.run(
    measurement,
    persist: _persist,
    isCurrent: () => !_disposed && isCurrent(),
    commit: save,
  );

  bool _disposed = false;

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
    _disposed = true;
    for (final notifier in _byType.values) {
      notifier.dispose();
    }
  }
}
