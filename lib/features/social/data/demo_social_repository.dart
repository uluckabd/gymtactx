import 'dart:async';
import 'dart:collection';
import 'dart:convert';
import 'dart:math';

import '../../achievements/model/achievement.dart';
import '../../auth/data/demo_account.dart';
import '../model/gym_battle.dart';
import '../service/battle_scoring.dart';
import 'battle_repository.dart';
import 'invite_repository.dart';
import '../model/gym_invite.dart';
import '../../auth/session/app_session.dart';
import '../../coach/profile/data/coach_profile_mock_data.dart';
import '../../members/data/gym_member_mock_data.dart';
import '../../members/model/gym_membership.dart';
import '../../program/data/training_program_template_mock_data.dart';
import '../../workout/model/workout_session.dart';
import '../model/gym_together.dart';
import 'story_sources.dart';
import 'together_repository.dart';
import '../model/social_models.dart';
import '../service/social_policy.dart';
import 'social_repository.dart';

part 'social_demo_data.dart';
part 'social_inbox.dart';
part 'demo_together_repository.dart';
part 'demo_battle_repository.dart';
part 'demo_invite_repository.dart';

class DemoSocialRepository implements SocialRepository {
  DemoSocialRepository(AppSession session)
      : _session = session,
        _generation = session.generation,
        userId = _resolve(session),
        gymId = session.identity!.gymId {
    _check();
  }

  static final _data = _DemoData();
  final AppSession _session;
  final int _generation;
  @override
  final String userId;
  @override
  final String gymId;

  static String _resolve(AppSession session) {
    final identity = session.identity;
    if (identity == null || session.kind != SessionKind.demo) {
      throw SocialFailure.denied;
    }
    final account = identity.accountId;
    if (account == 'demo' || session.demoRole == DemoAccountRole.member) {
      if (identity.memberId != AppSession.demoIdentity.memberId) {
        throw SocialFailure.denied;
      }
      return _data.memberId;
    }
    if (session.demoRole == DemoAccountRole.coach) return DemoAccount.coachId;
    if (account == DemoAccount.coachId) throw SocialFailure.denied;
    return account;
  }

  void _check() {
    if (!_session.isCurrent(_generation) || _resolve(_session) != userId) {
      throw SocialFailure.expiredSession;
    }
    SocialPolicy.requireGym(gymId, _session.identity?.gymId);
    SocialPolicy.requireGym(gymId, _data.accounts[userId]?.gymId);
    if (_data.memberships[userId]?.isActive == false) {
      throw SocialFailure.denied;
    }
  }

  Friendship? _relation(String peer) =>
      _data.relations[_pair(userId, peer)];

  (String, String, String) _pair(String a, String b) =>
      a.compareTo(b) < 0 ? (gymId, a, b) : (gymId, b, a);

  bool _friend(String peer) =>
      _relation(peer)?.status == FriendshipStatus.accepted;

  bool _reachable(String peer) =>
      peer != userId &&
      _data.accounts[peer]?.gymId == gymId &&
      _data.memberships[peer]?.isActive != false &&
      _relation(peer)?.status != FriendshipStatus.blocked;

  @override
  Future<bool> canInteract(String peerId) async {
    _check();
    return _reachable(peerId);
  }

  bool _visible(String peer, SocialVisibility visibility) =>
      visibility == SocialVisibility.gym ||
      (visibility == SocialVisibility.friends && _friend(peer));

  bool _discoverable(String peer) =>
      _reachable(peer) && _visible(peer, _data.settings[peer]!.visibility);

  @override
  Stream<void> get changes => _data.changes.stream
      .where((gym) => gym == gymId && _session.isCurrent(_generation))
      .map((_) { _check(); });

  void _changed() => _data.changes.add(gymId);

  @override
  Future<List<FriendSuggestion>> suggestions() async {
    _check();
    final mine = _data.settings[userId]!;
    final friends = _data.accounts.keys.where((p) =>
        _discoverable(p) && _friend(p)).toList();
    final result = <FriendSuggestion>[];
    for (final id in _data.accounts.keys) {
      if (!_discoverable(id) || _friend(id) ||
          _relation(id)?.status == FriendshipStatus.pending) {
        continue;
      }
      final other = _data.settings[id]!;
      if (!other.receiveRequests) continue;
      result.add((
        profile: _data.profile(id),
        mutualFriends: friends.where((p) =>
            _data.relations[_pair(p, id)]?.status ==
                FriendshipStatus.accepted).length,
        similarTraining: mine.trainingStyle != null &&
            mine.trainingStyle == other.trainingStyle,
        similarTime: mine.trainingWindow != null &&
            mine.trainingWindow == other.trainingWindow,
      ));
    }
    int score(FriendSuggestion s) => s.mutualFriends * 3 +
        (s.similarTraining ? 1 : 0) + (s.similarTime ? 1 : 0);
    result.sort((a, b) => score(b).compareTo(score(a)));
    return List.unmodifiable(result);
  }

  void _disconnect(String peer) {
    _data.together.disconnect(gymId, userId, peer);
    _data.battles.disconnect(gymId, userId, peer);
    _data.favorites.remove((gymId, userId, peer));
    _data.favorites.remove((gymId, peer, userId));
    _data.inbox.removeWhere((_, n) => n.gymId == gymId &&
        _pair(n.sender, n.recipient) == _pair(userId, peer));
    for (final item in _data.events.values) {
      if (item.gymId != gymId) continue;
      if (item.userId == userId) _data.reactions[item.id]?.remove(peer);
      if (item.userId == peer) _data.reactions[item.id]?.remove(userId);
    }
  }

  @override
  Future<void> manage(String peerId, FriendAction action) async {
    _check();
    final link = _relation(peerId);
    if (action != FriendAction.unblock &&
        (!_reachable(peerId) || !_friend(peerId))) {
      throw SocialFailure.denied;
    }
    final key = (gymId, userId, peerId);
    switch (action) {
      case FriendAction.unblock:
        if (link?.status != FriendshipStatus.blocked ||
            link?.sender != userId ||
            _data.accounts[peerId]?.gymId != gymId) {
          throw SocialFailure.denied;
        }
        _data.relations.remove(_pair(userId, peerId));
      case FriendAction.remove:
        _disconnect(peerId);
        _data.relations.remove(_pair(userId, peerId));
      case FriendAction.favorite:
        _data.favorites.add(key);
      case FriendAction.unfavorite:
        _data.favorites.remove(key);
    }
    _changed();
  }

  @override
  Future<List<SocialProfile>> search(String query) async {
    _check();
    final term = query.trim().toLowerCase();
    return List.unmodifiable([
      for (final account in _data.accounts.values)
        if (_discoverable(account.userId) &&
            account.username.toLowerCase().contains(term))
          _data.profile(account.userId),
    ]);
  }

  @override
  Future<void> savePreferences(SocialPreferences preferences) async {
    _check();
    _data.settings[userId] = preferences;
    _changed();
  }

  @override
  Future<void> changeFriendship(String peerId, FriendshipStatus status) async {
    _check();
    if (!_reachable(peerId)) throw SocialFailure.denied;
    final old = _relation(peerId);
    final pending = old?.status == FriendshipStatus.pending;
    final request = status == FriendshipStatus.pending;
    final block = status == FriendshipStatus.blocked;
    if (request) {
      if (!_discoverable(peerId) || !_data.settings[peerId]!.receiveRequests) {
        throw SocialFailure.denied;
      }
      if (pending || _friend(peerId)) throw SocialFailure.duplicate;
    } else if (!block) {
      final cancel = status == FriendshipStatus.cancelled;
      if (!pending || (cancel ? old!.sender : old!.recipient) != userId) {
        throw SocialFailure.invalidTransition;
      }
    }
    final now = DateTime.now();
    final fresh = request || block;
    _data.relations[_pair(userId, peerId)] = (
      gymId: gymId,
      sender: fresh ? userId : old!.sender,
      recipient: fresh ? peerId : old!.recipient,
      requestedAt: fresh ? now : old!.requestedAt,
      updatedAt: now,
      status: status,
    );
    if (pending) {
      _data.inbox.removeWhere((_, n) =>
          n.kind == NoticeKind.request && n.gymId == gymId &&
          _pair(n.sender, n.recipient) == _pair(userId, peerId));
    }
    if (block) _disconnect(peerId);
    if (request || status == FriendshipStatus.accepted) {
      _send(peerId, request ? NoticeKind.request : NoticeKind.accepted,
          now.microsecondsSinceEpoch.toString());
    }
    _changed();
  }

  @override
  Future<void> publish(
    SocialSource source, {
    String? recipient,
    SocialVisibility visibility = SocialVisibility.friends,
  }) async {
    _check();
    SocialPolicy.validate(source, recipient);
    final prefs = _data.settings[userId]!;
    if (!prefs.allows(source.event) ||
        (recipient != null && (!_reachable(recipient) || !_friend(recipient)))) {
      throw SocialFailure.denied;
    }
    if (source.date.isAfter(DateTime.now())) throw SocialFailure.denied;
    if (source.event == SocialEvent.workoutStarted &&
        _data.finished.contains((gymId, userId, source.sourceId))) {
      throw SocialFailure.denied;
    }
    if (source.event == SocialEvent.workoutCompleted) {
      _data.finished.add((gymId, userId, source.sourceId));
    }
    final item = _data.add(gymId, userId, source,
        recipient == null ? visibility : SocialVisibility.friends, recipient);
    if (prefs.visibility != SocialVisibility.private &&
        item.visibility != SocialVisibility.private && _live(item)) {
      for (final peer in _data.accounts.keys) {
        if ((recipient == null || peer == recipient) &&
            _reachable(peer) && _friend(peer)) {
          _send(peer, _noticeKind(source.event), item.id, item);
        }
      }
    }
    _changed();
  }

  @override
  Future<void> endWorkout(String sourceId) async {
    _check();
    if (_data.finished.add((gymId, userId, sourceId))) _changed();
  }

  String? get ownPhoto {
    _check();
    return _data.profile(userId).photoUrl;
  }

  List<SocialNotice> notices() {
    _check();
    return _notices();
  }

  bool _live(SocialActivity item) =>
      item.source.event != SocialEvent.workoutStarted ||
      (!_data.finished.contains((gymId, item.userId, item.source.sourceId)) &&
          DateTime.now().difference(item.source.date) < const Duration(hours: 6));

  bool _canRead(SocialActivity activity) {
    if (activity.gymId != gymId || !_live(activity)) return false;
    final author = activity.userId;
    final target = activity.recipient;
    if (author == userId) {
      return target == null || (_reachable(target) && _friend(target));
    }
    if (!_friend(author) || !_discoverable(author) ||
        !_data.settings[author]!.allows(activity.source.event)) {
      return false;
    }
    if (target != null) return target == userId && _friend(author);
    return _visible(author, activity.visibility);
  }

  @override
  Future<void> react(String activityId, Motivation? value) async {
    _check();
    final item = _data.events[activityId];
    if (item == null || !_canRead(item) || item.userId == userId ||
        item.recipient != null) {
      throw SocialFailure.denied;
    }
    final entries = _data.reactions.putIfAbsent(activityId, () => {});
    if (value == null) {
      entries.remove(userId);
    } else {
      entries[userId] = (
        activityId: activityId, gymId: gymId, userId: userId,
        value: value, date: DateTime.now(),
      );
      _send(item.userId, NoticeKind.reaction, activityId, item);
    }
    _changed();
  }

  @override
  Future<ReactionSummary> reactionSummary(String activityId) async {
    _check();
    final item = _data.events[activityId];
    if (item == null || !_canRead(item)) throw SocialFailure.denied;
    return _summary(item);
  }

  ReactionSummary _summary(SocialActivity item) {
    final counts = <Motivation, int>{};
    final entries = _data.reactions[item.id];
    if (entries != null) {
      for (final r in entries.values) {
        if (r.gymId != gymId || (r.userId != userId && !_reachable(r.userId))) {
          continue;
        }
        counts[r.value] = (counts[r.value] ?? 0) + 1;
      }
    }
    return (counts: Map<Motivation, int>.unmodifiable(counts),
        mine: entries?[userId]?.value);
  }

  @override
  Future<SocialOverview> overview({String? cursor, int limit = 25}) async {
    _check();
    if (limit < 1 || limit > 100) throw SocialFailure.denied;
    final relationships = <Friendship>[];
    final people = <String>{};
    final blocked = <String>{};
    final favorites = <String>{};
    for (final link in _data.relations.values) {
      if (link.gymId != gymId ||
          (link.sender != userId && link.recipient != userId)) {
        continue;
      }
      final peer = link.sender == userId ? link.recipient : link.sender;
      if (link.status == FriendshipStatus.blocked && link.sender == userId &&
          _data.accounts[peer]?.gymId == gymId) {
        blocked.add(peer);
      }
      if (!_reachable(peer)) continue;
      relationships.add(link);
      if (_discoverable(peer)) people.add(peer);
      if (_data.favorites.contains((gymId, userId, peer))) favorites.add(peer);
    }
    final anchor = cursor == null ? null : _data.events[cursor];
    if (cursor != null && (anchor == null || !_canRead(anchor) || anchor.userId == userId)) {
      throw SocialFailure.denied;
    }
    final items = _data.timeline[gymId] ?? const <SocialActivity>[];
    final page = items.where((a) =>
        (anchor == null || _activityOrder(a, anchor) > 0) &&
        a.userId != userId && _canRead(a)).take(limit + 1).toList();
    final hasMore = page.length > limit;
    if (hasMore) page.removeLast();
    return (
      me: _data.profile(userId),
      preferences: _data.settings[userId]!,
      people: List<SocialProfile>.unmodifiable(people.map(_data.profile)),
      relationships: List<Friendship>.unmodifiable(relationships),
      activities: List<SocialActivity>.unmodifiable(page),
      notices: _notices(),
      blocked: Set<String>.unmodifiable(blocked),
      favorites: Set<String>.unmodifiable(favorites),
      reactions: Map<String, ReactionSummary>.unmodifiable({
        for (final a in page) a.id: _summary(a),
      }),
      nextCursor: hasMore ? page.last.id : null,
    );
  }
}
