part of 'demo_social_repository.dart';

NoticeKind _noticeKind(SocialEvent event) => switch (event) {
  SocialEvent.workoutStarted => NoticeKind.started,
  SocialEvent.workoutCompleted => NoticeKind.completed,
  SocialEvent.personalRecord => NoticeKind.record,
  SocialEvent.achievementEarned => NoticeKind.achievement,
  SocialEvent.workoutInvitation => NoticeKind.workoutInvitation,
  SocialEvent.challengeInvitation => NoticeKind.challengeInvitation,
  SocialEvent.challengeCompleted => NoticeKind.challengeCompleted,
};

extension _SocialInbox on DemoSocialRepository {
  _DemoData get _store => DemoSocialRepository._data;

  bool _allowed(SocialNotice n) {
    final prefs = _store.settings[n.recipient]!;
    final link = _store.relations[_pair(n.sender, n.recipient)];
    if (n.kind == NoticeKind.request) {
      return prefs.notifyRequests && prefs.receiveRequests &&
          link?.status == FriendshipStatus.pending && link?.sender == n.sender;
    }
    if (link?.status != FriendshipStatus.accepted) return false;
    if (n.kind == NoticeKind.accepted) return prefs.notifyAccepted;
    final item = _store.events[n.activityId];
    if (item == null || item.gymId != gymId || !_live(item)) return false;
    final owner = _store.settings[item.userId]!;
    if (!owner.allows(item.source.event) ||
        owner.visibility == SocialVisibility.private ||
        item.visibility == SocialVisibility.private) {
      return false;
    }
    if (n.kind == NoticeKind.reaction) {
      return prefs.notifyReactions && item.userId == n.recipient &&
          _store.reactions[item.id]?[n.sender] != null;
    }
    if (!prefs.wants(item.source.event)) return false;
    if (item.recipient != null) return item.recipient == n.recipient;
    return prefs.notifyFriends || (prefs.notifyFavorites &&
        _store.favorites.contains((gymId, n.recipient, n.sender)));
  }

  void _send(String peer, NoticeKind kind, String sourceId,
      [SocialActivity? activity]) {
    final now = DateTime.now();
    final key = (gymId, userId, peer, kind);
    final previous = _store.lastSent[key];
    final id = jsonEncode([gymId, userId, peer, kind.name, sourceId]);
    if (_store.inbox.containsKey(id) ||
        (previous != null &&
            now.difference(previous) < const Duration(minutes: 2))) {
      return;
    }
    final SocialNotice n = (
      gymId: gymId, sender: userId, recipient: peer,
      kind: kind, sourceId: sourceId, date: now, activityId: activity?.id,
    );
    if (!_allowed(n)) return;
    _store.lastSent[key] = now;
    _store.inbox[id] = n;
  }

  List<SocialNotice> _notices() {
    final items = _store.inbox.values.where((n) =>
        n.gymId == gymId && n.recipient == userId &&
        _reachable(n.sender) && _allowed(n)).toList();
    items.addAll(DemoTogetherRepository(this).notices());
    items.addAll(DemoBattleRepository(this).notices());
    items.sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(items);
  }
}
