import '../model/social_models.dart';

/// Bind each instance to one authenticated session. Backend implementations
/// must derive the actor server-side, recheck live memberships, privacy and
/// blocks on every read/write and notification delivery, and enforce unique
/// usernames, unordered pairs and source keys transactionally. Social access
/// never grants gym administration rights. Map transport errors to unavailable.
abstract interface class SocialRepository {
  String get userId;
  String get gymId;
  /// Check current membership and blocks without exposing private profiles.
  Future<bool> canInteract(String peerId);
  Future<SocialOverview> overview({String? cursor, int limit = 25});
  Future<List<FriendSuggestion>> suggestions();
  Future<void> manage(String peerId, FriendAction action);
  Future<ReactionSummary> reactionSummary(String activityId);
  Future<void> react(String activityId, Motivation? value);
  Future<void> endWorkout(String sourceId);
  /// Invalidate and re-fetch authorized state on live status or graph changes.
  Stream<void> get changes;
  Future<List<SocialProfile>> search(String query);
  Future<void> savePreferences(SocialPreferences preferences);
  Future<void> changeFriendship(String peerId, FriendshipStatus status);
  Future<void> publish(
    SocialSource source, {
    String? recipient,
    SocialVisibility visibility = SocialVisibility.friends,
  });
}

/// Server only. Authenticate both parties again at delivery, verify consent,
/// friendship and blocks, and atomically enforce idempotency and rate limits.
abstract interface class SocialPushGateway {
  Future<void> deliver(SocialNotice notice);
}
