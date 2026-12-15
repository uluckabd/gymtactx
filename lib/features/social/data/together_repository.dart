import '../model/gym_together.dart';
import 'story_sources.dart';

/// Bind to an authenticated gym membership. Server implementations must
/// authorize every participant and validate program access, workout ownership
/// and attendance against stored history. Atomically compare revision, reserve
/// capacity, enforce one link per workout and deduplicate notification events.
abstract interface class TogetherRepository {
  String get gymId;
  String get userId;
  Stream<void> get changes;
  /// Resolve the peer from the current gym directory and accepted graph.
  Future<bool> canInvite(String peerId);
  Future<TogetherEvent> create(TogetherPlan plan, Set<String> guests);
  Future<List<TogetherEvent>> between(DateTime from, DateTime until);
  Future<TogetherEvent> apply(String id, DateTime revision, TogetherAction action);
  CompletedSocialResult? completedTeamWorkout(String id);
}
