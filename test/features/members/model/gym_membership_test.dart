import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/members/model/gym_membership.dart';

void main() {
  group('GymMembership tarih hesaplama testleri', () {
    test('1 aylık üyelik doğru hesaplanmalı', () {
      final startDate = DateTime(2026, 1, 15);

      final endDate = GymMembership.calculateEndDate(startDate, 1);

      expect(endDate, DateTime(2026, 2, 15));
    });

    test('3 aylık üyelik doğru hesaplanmalı', () {
      final endDate = GymMembership.calculateEndDate(DateTime(2026, 1, 15), 3);

      expect(endDate, DateTime(2026, 4, 15));
    });

    test('6 aylık üyelik doğru hesaplanmalı', () {
      final endDate = GymMembership.calculateEndDate(DateTime(2026, 1, 15), 6);

      expect(endDate, DateTime(2026, 7, 15));
    });

    test('12 aylık üyelik sonraki yıla geçmeli', () {
      final endDate = GymMembership.calculateEndDate(DateTime(2026, 1, 15), 12);

      expect(endDate, DateTime(2027, 1, 15));
    });

    test('Ay sonundaki üyelik doğru hesaplanmalı', () {
      final endDate = GymMembership.calculateEndDate(DateTime(2026, 1, 31), 1);

      expect(endDate, DateTime(2026, 2, 28));
    });

    test('Artık yıl doğru hesaplanmalı', () {
      final endDate = GymMembership.calculateEndDate(DateTime(2028, 1, 31), 1);

      expect(endDate, DateTime(2028, 2, 29));
    });

    test('Aralık ayından sonraki yıla geçilmeli', () {
      final endDate = GymMembership.calculateEndDate(DateTime(2026, 12, 15), 1);

      expect(endDate, DateTime(2027, 1, 15));
    });
  });
}
