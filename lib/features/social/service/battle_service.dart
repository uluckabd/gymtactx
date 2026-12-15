import '../../auth/session/app_session.dart';
import '../data/battle_repository.dart';
import '../data/demo_social_repository.dart';
import '../data/story_sources.dart';
import '../model/gym_battle.dart';
import '../model/social_models.dart';
import 'social_policy.dart';

class BattleService {
  factory BattleService.demo(AppSession session, {BattleRestArchive? restArchive}) {
    final bridge = session.social;
    if (bridge == null) throw SocialFailure.denied;
    return BattleService._(session, DemoBattleRepository(bridge.repo, restArchive: restArchive));
  }

  factory BattleService.verified(AppSession session, BattleRepository source) {
    if (session.kind != SessionKind.verified || source is DemoBattleRepository ||
        source.userId != session.identity?.accountId) {
      throw SocialFailure.denied;
    }
    return BattleService._(session, source);
  }

  BattleService._(this.session, this._repo) : _generation = session.generation {
    _check();
  }

  final AppSession session;
  final BattleRepository _repo;
  final int _generation;
  bool get current => session.isCurrent(_generation);
  Stream<void> get changes => _repo.changes.where((_) => current);

  void _check() {
    if (!current) throw SocialFailure.expiredSession;
    SocialPolicy.requireGym(session.identity?.gymId, _repo.gymId);
  }

  Future<T> _guard<T>(Future<T> Function() operation) async {
    _check();
    try {
      final value = await operation();
      _check();
      return value;
    } catch (_) {
      _check();
      rethrow;
    }
  }

  Future<bool> canInvite(String peer) => _guard(() => _repo.canInvite(peer));

  Future<String> create(BattlePlan plan, Set<String> guests,
      {int? personalTarget, bool shareContribution = false}) => _guard(() async {
    plan.validate();
    final ids = Set<String>.unmodifiable(guests);
    for (final peer in ids) {
      SocialPolicy.requirePeer(_repo.userId, peer);
      if (!await _repo.canInvite(peer)) throw SocialFailure.denied;
      _check();
    }
    return _repo.create(plan, ids, personalTarget: personalTarget,
        shareContribution: shareContribution);
  });

  void _access(GymBattle battle) {
    SocialPolicy.requireGym(_repo.gymId, battle.gymId);
    if (battle.owner != _repo.userId &&
        !battle.participants.containsKey(_repo.userId)) {
      throw SocialFailure.denied;
    }
  }

  Future<void> act(GymBattle battle, BattleAction action,
      {int? personalTarget, bool shareContribution = false}) => _guard(() {
    _access(battle);
    if ((action == BattleAction.cancel || action == BattleAction.start) &&
        battle.owner != _repo.userId) {
      throw SocialFailure.denied;
    }
    return _repo.act(battle.id, action, personalTarget: personalTarget,
        shareContribution: shareContribution);
  });

  Future<BattleOverview> overview() => _guard(() async {
    final overview = await _repo.overview();
    for (final battle in overview.battles) {
      _access(battle);
    }
    return overview;
  });

  CompletedSocialResult? wonChallenge(String id) {
    _check();
    final result = _repo.wonChallenge(id);
    if (result != null) {
      SocialPolicy.requireGym(_repo.gymId, result.gymId);
      if (result.id != id || result.accountId != session.identity!.accountId) {
        throw SocialFailure.denied;
      }
    }
    return result;
  }
}
