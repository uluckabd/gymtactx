import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/data/athlete_local_history_source.dart';

void main() {
  test('Doğru üyenin geçmişi okunur', () async {
    var readCount = 0;

    final source = AthleteLocalHistorySource(
      memberId: 'member_1',
      gymId: 'gym_1',
      readHistory: () {
        readCount++;
        return [];
      },
    );

    final samples = await source.loadSamples(
      memberId: 'member_1',
      gymId: 'gym_1',
    );

    expect(samples, isEmpty);
    expect(readCount, 1);
  });

  test('Başka üyenin verisine erişilemez', () async {
    final source = AthleteLocalHistorySource(
      memberId: 'member_1',
      gymId: 'gym_1',
      readHistory: () => throw StateError('Unexpected read'),
    );

    await expectLater(
      source.loadSamples(memberId: 'member_2', gymId: 'gym_1'),
      throwsStateError,
    );
  });

  test('Farklı salon bağlamı kabul edilmez', () async {
    final source = AthleteLocalHistorySource(
      memberId: 'member_1',
      gymId: 'gym_1',
      readHistory: () => throw StateError('Unexpected read'),
    );

    await expectLater(
      source.loadSamples(memberId: 'member_1', gymId: 'gym_2'),
      throwsStateError,
    );
  });

  test('Her istekte güncel geçmiş okunur', () async {
    var readCount = 0;

    final source = AthleteLocalHistorySource(
      memberId: 'member_1',
      gymId: 'gym_1',
      readHistory: () {
        readCount++;
        return [];
      },
    );

    for (var i = 0; i < 2; i++) {
      await source.loadSamples(memberId: 'member_1', gymId: 'gym_1');
    }

    expect(readCount, 2);
  });
}
