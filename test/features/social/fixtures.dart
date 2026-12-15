import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/program/model/exercise.dart';
import 'package:gymtactx/features/social/model/gym_battle.dart';
import 'package:gymtactx/features/social/model/gym_together.dart';
import 'package:gymtactx/features/social/model/social_models.dart';
import 'package:gymtactx/features/workout/data/workout_mock_data.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';

export 'package:flutter_test/flutter_test.dart';
export 'package:gymtactx/features/auth/session/app_session.dart';
export 'package:gymtactx/features/social/model/social_models.dart';
export 'package:gymtactx/features/social/model/gym_together.dart';
export 'package:gymtactx/features/social/model/gym_battle.dart';
export 'package:gymtactx/features/social/service/social_service.dart';
export 'package:gymtactx/features/social/service/together_service.dart';
export 'package:gymtactx/features/social/service/battle_service.dart';
export 'package:gymtactx/features/workout/model/workout_session.dart';

const member = 'user_001', coach = 'coach_001', peer = 'social_member_007';
const foreign = 'social_guest_002';
final denied = throwsA(SocialFailure.denied);
AppSession login([String name = 'uye']) {
  final session = AppSession();
  addTearDown(session.dispose);
  if (name == foreign) {
    session.start((accountId: foreign, gymId: 'gym_002', memberId: 'other'));
  } else {
    session.startDemo(name);
  }
  return session;
}

WorkoutSession done(DateTime end, {bool full = false}) {
  final w = createSampleWorkout()
    ..startedAt = end.subtract(const Duration(milliseconds: 10))
    ..finishedAt = end
    ..status = WorkoutSessionStatus.completed;
  for (final e in w.exercises) {
    for (final s in e.sets) {
      s.isCompleted = true;
      if (!full) return w;
    }
  }
  return w;
}

TogetherPlan meeting(DateTime start, {bool weekly = false, int capacity = 2}) =>
    TogetherPlan(
      title: 'Birlikte',
      start: start,
      end: start.add(const Duration(hours: 1)),
      category: ExerciseCategory.strength,
      capacity: capacity,
      weekly: weekly,
    );

BattlePlan challenge(
  BattleKind kind, {
  DateTime? start,
  DateTime? end,
  int target = 1,
  BingoBoard? board,
}) => BattlePlan(
  kind: kind,
  title: 'Hedef',
  capacity: 2,
  target: target,
  board: board,
  start: start ?? DateTime.now().subtract(const Duration(hours: 1)),
  end: end ?? DateTime.now().add(const Duration(days: 5)),
);

SocialSource source(
  String id, [
  SocialEvent type = SocialEvent.workoutCompleted,
]) => (event: type, sourceId: id, date: DateTime.now());
