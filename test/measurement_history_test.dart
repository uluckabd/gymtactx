import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/progress/data/measurement_store.dart';
import 'package:gymtactx/features/progress/model/body_measurement.dart';
import 'package:gymtactx/features/progress/model/measurement_history.dart';

BodyMeasurement weight(int month, int day, double value) => BodyMeasurement(
  type: MeasurementType.weight,
  value: value,
  date: DateTime(2025, month, day),
);

void main() {
  test(
    'store replaces the same day and keeps earlier snapshots independent',
    () {
      final store = MeasurementStore();
      addTearDown(store.dispose);
      final list = store.measurements(MeasurementType.weight);
      final first = weight(2, 28, 80);
      store.save(first);
      final original = list.value;
      final replacement = weight(2, 28, 79);
      store.save(replacement);
      final earlier = weight(2, 1, 81);
      store.save(earlier);
      expect(list.value, [earlier, replacement]);
      expect(original, [first]);
      expect(() => original.clear(), throwsUnsupportedError);
    },
  );

  test(
    'period includes the clamped end of February and reports monthly changes',
    () {
      final before = weight(2, 27, 81);
      final february = weight(2, 28, 80);
      final march = weight(3, 1, 79);
      final april = weight(4, 29, 78);
      final history = MeasurementHistory([before, february, march, april]);
      expect(
        history.forPeriod(MeasurementPeriod.threeMonths, DateTime(2025, 5, 31)),
        [february, march, april],
      );
      expect(history.monthlyChanges().map((item) => item.previous), [
        march,
        february,
      ]);
      expect(measurementDaysBetween(february.date, march.date), 1);
    },
  );
}
