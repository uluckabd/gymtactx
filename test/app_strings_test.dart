import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/product/language/app_strings.dart';

void main() {
  const strings = AppStrings();

  test(
    'formats signed percentages, weights and Turkish decimal separators',
    () {
      expect(strings.formatPercentage(-12.5), '-%12,5');
      expect(strings.formatPercentage(12.5, showPositiveSign: true), '+%12,5');
      expect(strings.formatWeight(1234.5, groupThousands: true), '1.234,5 kg');
      expect(strings.previousPeriodChange(0), 'Önceki dönem: +%0,0');
    },
  );

  test('builds messages from the supplied code and shared calendar names', () {
    expect(strings.demoCodeMessage('654321'), 'Test doğrulama kodu: 654321');
    expect(strings.dayAndMonth(28, 11), '28 Kasım');
    expect(strings.appName, '${strings.brandName}${strings.brandAccent}');
  });
}
