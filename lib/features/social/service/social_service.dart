import '../../auth/session/app_session.dart';
import '../data/demo_social_repository.dart';
import '../data/social_repository.dart';
import '../model/social_models.dart';
import 'social_policy.dart';

class SocialService {
  factory SocialService.demo(AppSession session) =>
      SocialService._(session, DemoSocialRepository(session));

  factory SocialService.verified(AppSession session, SocialRepository repo) {
    if (session.kind != SessionKind.verified || repo is DemoSocialRepository ||
        session.identity?.accountId != repo.userId) {
      throw SocialFailure.denied;
    }
    return SocialService._(session, repo);
  }

  SocialService._(this.session, this._repo) : _generation = session.generation {
    _check();
  }

  final AppSession session;
  final SocialRepository _repo;
  final int _generation;

  bool get current => session.isCurrent(_generation);

  void _check() {
    if (!current) throw SocialFailure.expiredSession;
    SocialPolicy.requireGym(session.identity?.gymId, _repo.gymId);
  }

  Future<T> _guard<T>(Future<T> Function() read) async {
    _check();
    try {
      final result = await read();
      _check();
      return result;
    } catch (error) {
      _check();
      if (error is SocialFailure) rethrow;
      throw SocialFailure.unavailable;
    }
  }

  Future<List<SocialProfile>> search(String query) => _guard(() async {
    final profiles = await _repo.search(query);
    for (final profile in profiles) {
      SocialPolicy.requireGym(_repo.gymId, profile.gymId);
      SocialPolicy.requirePeer(_repo.userId, profile.userId);
    }
    return profiles;
  });

  Stream<void> get changes => _repo.changes.where((_) => current);

  Future<List<FriendSuggestion>> suggestions() => _guard(() async {
    final list = await _repo.suggestions();
    for (final s in list) {
      SocialPolicy.requireGym(_repo.gymId, s.profile.gymId);
      SocialPolicy.requirePeer(_repo.userId, s.profile.userId);
    }
    return list;
  });

  Future<void> manage(String id, FriendAction action) => _guard(() async {
    SocialPolicy.requirePeer(_repo.userId, id);
    if (action != FriendAction.unblock) await _requirePeer(id);
    _check();
    await _repo.manage(id, action);
  });

  Future<ReactionSummary> reactionSummary(String activityId) =>
      _guard(() => _repo.reactionSummary(activityId));

  Future<void> react(SocialActivity item, Motivation? value) =>
      _guard(() async {
        SocialPolicy.requireGym(_repo.gymId, item.gymId);
        await _requirePeer(item.userId);
        _check();
        await _repo.react(item.id, value);
      });

  Future<void> endWorkout(String id) => _guard(() => _repo.endWorkout(id));

  Future<SocialOverview> overview({String? cursor, int limit = 25}) =>
      _guard(() async {
    final result = await _repo.overview(cursor: cursor, limit: limit);
    final me = _repo.userId;
    if (result.me.userId != me) throw SocialFailure.denied;
    for (final gym in [
      result.me.gymId,
      ...result.people.map((p) => p.gymId),
      ...result.relationships.map((r) => r.gymId),
      ...result.activities.map((a) => a.gymId),
      ...result.notices.map((n) => n.gymId),
    ]) {
      SocialPolicy.requireGym(_repo.gymId, gym);
    }
    if (result.relationships.any((r) => r.sender != me && r.recipient != me) ||
        result.notices.any((n) => n.recipient != me) ||
        result.activities.any((a) =>
            a.recipient != null && a.userId != me && a.recipient != me)) {
      throw SocialFailure.denied;
    }
    final friends = {
      for (final r in result.relationships)
        if (r.status == FriendshipStatus.accepted)
          r.sender == me ? r.recipient : r.sender,
    };
    if (result.activities.any((a) => !friends.contains(a.userId) ||
        a.visibility == SocialVisibility.private)) {
      throw SocialFailure.denied;
    }
    return result;
  });

  Future<void> savePreferences(SocialPreferences preferences) =>
      _guard(() => _repo.savePreferences(preferences));

  Future<void> _requirePeer(String id) async {
    SocialPolicy.requirePeer(_repo.userId, id);
    if (!await _repo.canInteract(id)) throw SocialFailure.denied;
  }

  Future<void> changeFriendship(String peerId, FriendshipStatus status) =>
      _guard(() async {
        await _requirePeer(peerId);
        _check();
        await _repo.changeFriendship(peerId, status);
      });

  Future<void> publish(
    SocialSource source, {
    SocialProfile? recipient,
    SocialVisibility visibility = SocialVisibility.friends,
  }) => _guard(() async {
    SocialPolicy.validate(source, recipient?.userId);
    if (recipient != null) {
      SocialPolicy.requireGym(_repo.gymId, recipient.gymId);
      await _requirePeer(recipient.userId);
      _check();
    }
    await _repo.publish(
      source,
      recipient: recipient?.userId,
      visibility: visibility,
    );
  });
}
