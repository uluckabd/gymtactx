import '../../athlete_intelligence/service/athlete_adherence_analyzer.dart';
import '../model/gym_battle.dart';
import 'story_sources.dart';

/// The server must derive actor, membership and coach scope from auth.
/// Recheck blocks, participation and source ownership on each operation.
/// Freeze rules and personal goals before scoring. Commit capacity, unique
/// workout credits, final results, awards and notification keys atomically.
/// Never accept a client-computed score or expose raw source records.
abstract interface class BattleRepository {
  String get gymId;
  String get userId;
  Stream<void> get changes;
  Future<bool> canInvite(String user);
  Future<String> create(BattlePlan plan, Set<String> invitees,
      {int? personalTarget, bool shareContribution = false});
  Future<void> act(String id, BattleAction action,
      {int? personalTarget, bool shareContribution = false});
  Future<BattleOverview> overview();
  CompletedSocialResult? wonChallenge(String id);
}

/// Optional trusted archive, not an end-user completion command. Only return
/// historical rest prescriptions with complete, verified no-training coverage
/// for the full local day. A missing calendar item is insufficient.
abstract interface class BattleRestArchive {
  Iterable<AthletePlanEntry> confirmedDays({
    required String gymId,
    required String memberId,
    required DateTime since,
    required DateTime until,
  });
}
