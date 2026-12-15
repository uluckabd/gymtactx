import 'package:flutter/foundation.dart';

import '../../achievements/model/achievement.dart';
import '../../auth/session/app_session.dart';
import '../../profile/model/user_profile.dart';

typedef WeeklyWorkoutGoal = ({String id, DateTime monday, int target});

/// Trusted providers must verify completion, membership at the current gym
/// and inclusion of the current account. No names or photos cross this API.
typedef CompletedSocialResult = ({
  String id,
  String gymId,
  String accountId,
  DateTime completedAt,
  int? participantCount,
});

/// Optional session-owned sources. Notify on changes including revocations.
/// Only return achieved results and goals from the authoritative record.
abstract interface class StorySources implements Listenable {
  SessionIdentity get identity;
  SessionKind get kind;
  UserProfile? get profile;
  WeeklyWorkoutGoal? weeklyGoal(String id);
  CompletedSocialResult? completedTeamWorkout(String id);
  CompletedSocialResult? wonChallenge(String id);
}

abstract interface class TeamStorySource implements Listenable {
  AppSession get teamSession;
  CompletedSocialResult? completedTeamWorkout(String id);
}

abstract interface class BattleStorySource implements Listenable {
  AppSession get battleSession;
  List<Achievement> get battleAwards;
  CompletedSocialResult? wonChallenge(String id);
}
