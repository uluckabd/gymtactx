enum SocialRole { member, coach }
enum SocialVisibility { private, friends, gym }
enum FriendshipStatus { pending, accepted, rejected, cancelled, blocked }

enum SocialEvent {
  workoutStarted,
  workoutCompleted,
  personalRecord,
  achievementEarned,
  workoutInvitation,
  challengeInvitation,
  challengeCompleted;

  bool get invitation =>
      this == workoutInvitation || this == challengeInvitation;
}

class SocialPreferences {
  const SocialPreferences({
    this.visibility = SocialVisibility.private,
    this.receiveRequests = false,
    this.shareStart = false,
    this.shareFinish = false,
    this.shareAchievements = false,
    this.notifyRequests = true,
    this.notifyWorkouts = true,
    this.notifyChallenges = true,
    this.notifyFriends = false,
    this.notifyFavorites = false,
    this.notifyAccepted = true,
    this.notifyReactions = false,
    this.notifyStarts = true,
    this.notifyFinishes = true,
    this.notifyRecords = true,
    this.trainingStyle,
    this.trainingWindow,
  });

  final SocialVisibility visibility;
  final bool receiveRequests, shareStart, shareFinish, shareAchievements;
  final bool notifyRequests, notifyWorkouts, notifyChallenges, notifyFriends;

  final bool notifyFavorites, notifyAccepted, notifyReactions;
  final bool notifyStarts, notifyFinishes, notifyRecords;
  // Optional, explicitly shared matching categories only.
  final TrainingStyle? trainingStyle;
  final TrainingWindow? trainingWindow;

  bool allows(SocialEvent event) => switch (event) {
    SocialEvent.workoutStarted => shareStart,
    SocialEvent.workoutCompleted => shareFinish,
    SocialEvent.workoutInvitation || SocialEvent.challengeInvitation => true,
    _ => shareAchievements,
  };

  bool wants(SocialEvent event) => switch (event) {
    SocialEvent.workoutInvitation => notifyWorkouts,
    SocialEvent.challengeInvitation ||
    SocialEvent.challengeCompleted => notifyChallenges,
    SocialEvent.workoutStarted => notifyStarts,
    SocialEvent.workoutCompleted => notifyFinishes,
    SocialEvent.personalRecord => notifyRecords,
    _ => true,
  };
}

typedef SocialProfile = ({
  String userId,
  String username,
  String displayName,
  String? photoUrl,
  SocialRole role,
  String? gymId,
  SocialVisibility visibility,
  bool receiveRequests,
});

typedef Friendship = ({
  String gymId,
  String sender,
  String recipient,
  DateTime requestedAt,
  DateTime updatedAt,
  FriendshipStatus status,
});

/// Only opaque source keys are allowed. No workout payload or location.
typedef SocialSource = ({SocialEvent event, String sourceId, DateTime date});

typedef SocialActivity = ({
  String id,
  String gymId,
  String userId,
  SocialSource source,
  SocialVisibility visibility,
  String? recipient,
});

/// A notification references a currently accessible request or activity.
typedef SocialNotice = ({
  String gymId,
  String sender,
  String recipient,
  DateTime date,
  String? activityId,
  String sourceId,
  NoticeKind kind,
});

typedef SocialOverview = ({
  SocialProfile me,
  SocialPreferences preferences,
  List<SocialProfile> people,
  List<Friendship> relationships,
  List<SocialActivity> activities,
  List<SocialNotice> notices,
  Set<String> favorites,
  Set<String> blocked,
  Map<String, ReactionSummary> reactions,
  String? nextCursor,
});

enum SocialFailure implements Exception {
  expiredSession, denied, invalidTransition, duplicate, unavailable
}

enum TrainingStyle { strength, endurance, mobility, mixed }
enum TrainingWindow { morning, afternoon, evening }
enum Motivation { fire, strength, applause, congratulations, like }
enum NoticeKind {
  request, accepted, started, completed, record, achievement, reaction,
  battleInvite, battleStart, battleGoal, battleResult,
  workoutAccepted, workoutReminder, workoutMoved, workoutCancelled,
  workoutInvitation, challengeInvitation, challengeCompleted
}

typedef SocialReaction = ({
  String activityId,
  String userId,
  String gymId,
  Motivation value,
  DateTime date,
});

typedef ReactionSummary = ({
  Map<Motivation, int> counts,
  Motivation? mine,
});

typedef FriendSuggestion = ({
  SocialProfile profile,
  int mutualFriends,
  bool similarTraining,
  bool similarTime,
});

enum FriendAction { remove, unblock, favorite, unfavorite }

