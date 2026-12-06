import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';

void main() {
  test(
    'logout and same-account login invalidate an unfinished operation',
    () async {
      final session = AppSession();
      addTearDown(session.dispose);
      session.startDemo('member');
      final generation = session.generation;
      final response = Completer<void>();
      final operation = response.future.then((_) {
        if (session.isCurrent(generation)) {
          session.favorites.toggleExercise('exercise_001');
        }
      });
      session.end();
      expect(session.identity, isNull);
      expect(session.isCurrent(generation), isFalse);
      session.startDemo('member');
      response.complete();
      await operation;
      expect(session.kind, SessionKind.demo);
      expect(session.favorites.isExerciseFavorite('exercise_001'), isFalse);
    },
  );

  test(
    'verified session keeps its own IDs without seeding demo notifications',
    () {
      final session = AppSession();
      addTearDown(session.dispose);
      const identity = (accountId: 'account', gymId: 'gym', memberId: 'member');
      session.startVerified(identity);
      expect(session.kind, SessionKind.verified);
      expect(session.identity, identity);
      expect(session.notifications.notifications, isEmpty);
    },
  );
}
