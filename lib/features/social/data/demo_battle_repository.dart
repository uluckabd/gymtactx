part of 'demo_social_repository.dart';

class _BattleStore {
  final entries = <String, _Battle>{};
  final awards = <(String, String), Map<String, Achievement>>{};
  final lastInvite = <(String, String, String), DateTime>{};
  final notices = <String, SocialNotice>{};
  int sequence = 0;

  void disconnect(String gym, String a, String b) {
    for (final e in entries.values) {
      if (e.gym != gym || e.closed || !e.includes(a) || !e.includes(b)) continue;
      // Continuing a shared contest after a block can expose contributions.
      e.status = BattleStatus.cancelled;
    }
  }
}

class _Battle {
  _Battle(this.id, this.gym, this.owner, this.plan, this.coached);
  final String id, gym, owner;
  final BattlePlan plan;
  final bool coached;
  final members = <String, BattleMember>{};
  final targets = <String, int>{};
  final sharing = <String>{};
  final scores = <String, BattleLedger>{};
  BattleStatus status = BattleStatus.inviting;
  DateTime? activated, finished;
  int initialSize = 0;
  bool get closed => status == BattleStatus.cancelled ||
      status == BattleStatus.completed;
  bool includes(String id) => owner == id || members[id] == BattleMember.joined ||
      members[id] == BattleMember.invited;
  Iterable<String> get joined => members.keys.where(
      (id) => members[id] == BattleMember.joined);
  bool get team => plan.kind == BattleKind.team;
  double fraction(String id) => scores[id]?.progress.fraction ?? 0;
  double get total => initialSize == 0 ? 0 :
      joined.fold<double>(0, (sum, id) => sum + fraction(id)) / initialSize;
  bool achieved(String id) => members[id] == BattleMember.joined &&
      (team ? total >= plan.teamGoal && fraction(id) > 0 : fraction(id) >= 1);
}

class DemoBattleRepository implements BattleRepository {
  DemoBattleRepository(this._social, {this.restArchive});
  final BattleRestArchive? restArchive;
  final DemoSocialRepository _social;
  _DemoData get _data => DemoSocialRepository._data;
  _BattleStore get _store => _data.battles;
  @override
  String get userId => _social.userId;
  @override
  String get gymId => _social.gymId;
  @override
  Stream<void> get changes => _social.changes;

  bool _eligible(String id) => _data.accounts[id]?.gymId == gymId &&
      _data.memberships[id]?.isActive != false;
  bool _coach(String id) => _data.accounts[id]?.role == SocialRole.coach;
  bool _blocked(String a, String b) =>
      _data.relations[_social._pair(a, b)]?.status == FriendshipStatus.blocked;

  bool _allowed(String owner, String peer) {
    if (peer == owner || !_eligible(owner) || !_eligible(peer) ||
        _coach(peer) || _blocked(owner, peer)) {
      return false;
    }
    if (_coach(owner)) {
      return owner == DemoAccount.coachId && gymId == AppSession.demoIdentity.gymId &&
          _data.coaches[peer] == owner;
    }
    return _data.relations[_social._pair(owner, peer)]?.status ==
        FriendshipStatus.accepted;
  }

  bool _visible(_Battle e) => e.gym == gymId && e.includes(userId) &&
      _eligible(e.owner) && (e.owner == userId || _allowed(e.owner, userId)) &&
      !e.joined.any((other) => _blocked(userId, other));

  @override
  Future<bool> canInvite(String user) async {
    _social._check();
    return _allowed(userId, user);
  }

  @override
  Future<String> create(BattlePlan plan, Set<String> invitees,
      {int? personalTarget, bool shareContribution = false}) async {
    _social._check();
    plan.validate();
    final coached = _coach(userId);
    final size = invitees.length + (coached ? 0 : 1);
    if (size < 2 || size > plan.capacity) throw SocialFailure.invalidTransition;
    final target = personalTarget ?? plan.target;
    plan.validateTarget(target);
    for (final peer in invitees) {
      if (!_allowed(userId, peer) ||
          invitees.any((other) => _blocked(peer, other))) {
        throw SocialFailure.denied;
      }
    }
    final id = 'battle_${++_store.sequence}';
    final e = _Battle(id, gymId, userId, plan, coached);
    if (!coached) {
      e.members[userId] = BattleMember.joined;
      e.targets[userId] = target;
      if (shareContribution) e.sharing.add(userId);
    }
    for (final peer in invitees) {
      e.members[peer] = BattleMember.invited;
      _notify(e, peer, NoticeKind.battleInvite);
    }
    _store.entries[id] = e;
    _social._changed();
    return id;
  }

  @override
  Future<void> act(String id, BattleAction action,
      {int? personalTarget, bool shareContribution = false}) async {
    _social._check();
    final e = _store.entries[id];
    if (e == null || !_visible(e)) throw SocialFailure.denied;
    final now = DateTime.now();
    if (_advance(e, now)) {
      _social._changed();
      if (action == BattleAction.start && e.status == BattleStatus.active &&
          e.owner == userId) {
        return;
      }
    }
    if (e.closed) throw SocialFailure.invalidTransition;
    final inviting = e.status == BattleStatus.inviting;
    final member = e.members[userId];
    switch (action) {
      case BattleAction.accept:
      case BattleAction.decline:
        if (!inviting || member != BattleMember.invited) {
          throw SocialFailure.invalidTransition;
        }
        if (action == BattleAction.accept) {
          if (e.joined.length >= e.plan.capacity) throw SocialFailure.denied;
          final target = personalTarget ?? e.plan.target;
          e.plan.validateTarget(target);
          e.targets[userId] = target;
          e.members[userId] = BattleMember.joined;
          if (shareContribution) e.sharing.add(userId);
        } else {
          e.members[userId] = BattleMember.declined;
        }
      case BattleAction.leave:
        if (member != BattleMember.joined) throw SocialFailure.denied;
        e.members[userId] = BattleMember.left;
        e.sharing.remove(userId);
        e.scores.remove(userId);
        if (e.owner == userId || (!inviting && e.joined.length < 2)) {
          e.status = BattleStatus.cancelled;
        }
      case BattleAction.cancel:
        if (userId != e.owner) throw SocialFailure.denied;
        e.status = BattleStatus.cancelled;
      case BattleAction.start:
        if (userId != e.owner || !inviting || now.isBefore(e.plan.start) ||
            e.joined.length < 2) {
          throw SocialFailure.denied;
        }
        _activate(e, now);
    }
    _advance(e, now);
    _social._changed();
  }

  void _activate(_Battle e, DateTime when) {
    e.members.removeWhere((_, state) => state == BattleMember.invited);
    e.activated = when;
    e.initialSize = e.joined.length;
    e.status = BattleStatus.active;
    for (final id in e.joined) {
      e.scores[id] = BattleLedger(e.plan, e.targets[id]!, when);
      _award(id, 'first', 'İlk mücadele', when);
      if (e.team) _award(id, 'shared', 'İlk ortak hedef', when);
      _notify(e, id, NoticeKind.battleStart);
    }
  }

  bool _advance(_Battle e, DateTime now) {
    if (e.closed) return false;
    final old = e.status;
    if (!_eligible(e.owner) || e.joined.any((id) =>
        id != e.owner && !_allowed(e.owner, id))) {
      e.status = BattleStatus.cancelled;
      return true;
    }
    if (old == BattleStatus.inviting) {
      final pending = e.members.containsValue(BattleMember.invited);
      if (!now.isBefore(e.plan.end) || (!pending && e.joined.length < 2)) {
        e.status = BattleStatus.cancelled;
      } else if (!pending && !now.isBefore(e.plan.start)) {
        _activate(e, now);
      }
    }
    if (e.status == BattleStatus.active && !now.isBefore(e.plan.end)) {
      e.status = BattleStatus.completed;
      e.finished = e.plan.end;
      for (final id in e.joined) {
        if (e.fraction(id) > 0) {
          _award(id, 'completed', 'Tamamlanan mücadele', e.plan.end);
        }
        if (e.team && e.achieved(id)) {
          _award(id, 'team', 'Takım hedefi başarısı', e.plan.end);
        }
        _notify(e, id, NoticeKind.battleResult);
      }
    }
    return old != e.status;
  }

  void _award(String id, String key, String name, DateTime date) {
    final awards = _store.awards.putIfAbsent((gymId, id), () => {});
    final code = 'battle_$key';
    awards.putIfAbsent(code, () => Achievement(
      id: code, name: name, description: name, type: AchievementType.workout,
      tier: AchievementTier.bronze, target: 1, currentValue: 1, earnedDate: date,
    ));
  }

  void _notify(_Battle e, String id, NoticeKind kind) {
    if (!_data.settings[id]!.notifyChallenges) return;
    final key = jsonEncode([gymId, e.id, id, kind.name]);
    if (kind == NoticeKind.battleInvite) {
      final pair = (gymId, e.owner, id);
      final previous = _store.lastInvite[pair];
      final now = DateTime.now();
      if (previous != null &&
          now.difference(previous) < const Duration(minutes: 2)) {
        return;
      }
      _store.lastInvite[pair] = now;
    }
    _store.notices.putIfAbsent(key, () => (
      kind: kind, gymId: gymId, sender: e.owner, recipient: id,
      activityId: e.id, sourceId: key, date: DateTime.now(),
    ));
  }

  Iterable<SocialNotice> notices() sync* {
    _social._check();
    if (!_data.settings[userId]!.notifyChallenges) return;
    for (final n in _store.notices.values) {
      if (n.gymId != gymId || n.recipient != userId) continue;
      final e = _store.entries[n.activityId];
      if (e == null || !_visible(e) || e.status == BattleStatus.cancelled) {
        continue;
      }
      if (n.kind == NoticeKind.battleInvite &&
          e.members[userId] != BattleMember.invited) {
        continue;
      }
      if (n.kind == NoticeKind.battleStart && e.closed) continue;
      yield n;
    }
  }

  /// Only the session history listener can supply workouts. Links are
  /// rechecked after Together changes, even when a teammate is offline.
  Duration? sync({bool historyChanged = false}) {
    _social._check();
    final now = DateTime.now();
    DateTime? next;
    var dirty = false;
    for (final e in _store.entries.values) {
      if (e.gym != gymId || e.closed) continue;
      final changed = _advance(e, now);
      dirty = dirty || changed;
      if (e.closed) continue;
      final wake = e.plan.start.isAfter(now) ? e.plan.start : e.plan.end;
      if (next == null || wake.isBefore(next)) next = wake;
      if (e.status != BattleStatus.active) continue;
      var updated = false;
      final ledger = e.scores[userId];
      if (ledger != null && (historyChanged || changed)) {
        final history = _social._session.workoutHistory.sessions;
        // WorkoutHistoryStore prepends one immutable snapshot per commit.
        updated = ledger.ingest(changed ? history : history.take(1), now);
      }
      final archive = restArchive;
      final membership = _data.memberships[userId];
      if (ledger != null && archive != null && membership != null &&
          e.plan.board?.cells.contains(BingoTask.rest) == true) {
        final entries = archive.confirmedDays(
          gymId: gymId, memberId: membership.memberId,
          since: ledger.since, until: now,
        );
        for (final entry in entries) {
          if (ledger.confirmRest(entry, gymId: gymId,
              memberId: membership.memberId, now: now)) {
            updated = true;
          }
        }
      }
      if (e.plan.kind == BattleKind.bingo &&
          e.plan.board!.cells.contains(BingoTask.together)) {
        for (final link in _data.together.linked.entries) {
          final (gym, user, workout) = link.key;
          if (gym != gymId || !e.scores.containsKey(user)) continue;
          final event = _data.together.overrides[link.value];
          if (event == null || event.status != TogetherStatus.completed ||
              event.participants[user] != Attendance.completed ||
              event.updatedAt.isAfter(now) || !event.updatedAt.isBefore(e.plan.end) ||
              event.participants.values.where((p) => p == Attendance.completed).length < 2) {
            continue;
          }
          if (e.scores[user]!.confirmTogether(workout)) updated = true;
        }
      }
      if (updated) {
        dirty = true;
        for (final id in e.joined) {
          if (e.achieved(id)) _notify(e, id, NoticeKind.battleGoal);
        }
      }
    }
    if (dirty) _social._changed();
    return next?.difference(now);
  }

  GymBattle _view(_Battle e) {
    final share = e.plan.visibility == BattleVisibility.participants &&
        e.members[userId] == BattleMember.joined;
    final team = e.team ? (
      id: 'team_${e.id}',
      members: Set<String>.unmodifiable(e.joined.where((id) =>
          _eligible(id) && (id == userId || share || e.owner == userId))),
      size: e.initialSize == 0 ? e.joined.length : e.initialSize,
      goal: e.plan.teamGoal, progress: e.total,
    ) : null;
    return (
      id: e.id, owner: e.owner, gymId: gymId, plan: e.plan,
      status: e.status, activatedAt: e.activated, completedAt: e.finished,
      participants: Map<String, BattleMember>.unmodifiable({
        for (final p in e.members.entries)
          if (_eligible(p.key) && !_blocked(userId, p.key) &&
              (p.key == userId || e.owner == userId ||
                  (share && p.value == BattleMember.joined))) p.key: p.value,
      }),
      mine: e.scores[userId]?.progress,
      contributions: Map<String, double>.unmodifiable({
        for (final id in e.joined)
          if (_eligible(id) && (id == userId ||
              (share && e.sharing.contains(id)))) id: e.fraction(id),
      }),
      team: team,
    );
  }

  @override
  Future<BattleOverview> overview() async {
    sync();
    return (
      battles: List<GymBattle>.unmodifiable(
          _store.entries.values.where(_visible).map(_view)),
      achievements: List<Achievement>.unmodifiable(
          _store.awards[(gymId, userId)]?.values ?? const []),
    );
  }

  @override
  CompletedSocialResult? wonChallenge(String id) {
    _social._check();
    final e = _store.entries[id];
    if (e == null || !_visible(e) || e.status != BattleStatus.completed ||
        !e.achieved(userId)) {
      return null;
    }
    return (id: id, gymId: gymId, accountId: _social._session.identity!.accountId,
        completedAt: e.finished!, participantCount: null);
  }
}
