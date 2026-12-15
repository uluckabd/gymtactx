part of 'demo_social_repository.dart';

class _TogetherStore {
  final roots = <String, TogetherEvent>{};
  final overrides = <String, TogetherEvent>{};
  final cancelled = <String, DateTime>{};
  final linked = <(String, String, String), String>{};
  final notices = <String, SocialNotice>{};
  int sequence = 0;

  void disconnect(String gym, String a, String b) {
    for (final items in [roots, overrides]) {
      for (final entry in items.entries.toList()) {
        final event = entry.value;
        if (event.gymId != gym || (event.owner != a && event.owner != b)) {
          continue;
        }
        final peer = event.owner == a ? b : a;
        if (!event.participants.containsKey(peer) ||
            event.status == TogetherStatus.completed) {
          continue;
        }
        items[entry.key] = event.changed(
          members: Map.of(event.participants)..remove(peer),
        );
      }
    }
    notices.removeWhere((_, n) => n.gymId == gym &&
        ((n.sender == a && n.recipient == b) ||
         (n.sender == b && n.recipient == a)));
  }

  TogetherEvent? occurrence(String id) {
    final parts = id.split(':');
    if (parts.length != 2) return null;
    final root = roots[parts.first];
    final week = int.tryParse(parts.last);
    if (root == null || week == null || week < 0 || week > 500000 ||
        id != '${root.seriesId}:$week' || (!root.plan.weekly && week != 0)) {
      return null;
    }
    final saved = overrides[id];
    if (saved != null) return saved;
    if (cancelled.containsKey(root.seriesId)) return null;
    if (week == 0) return root;
    final t = root.plan.start;
    final start = DateTime(t.year, t.month, t.day + 7 * week,
        t.hour, t.minute, t.second, t.millisecond, t.microsecond);
    return TogetherEvent(
      id: id, seriesId: root.seriesId, gymId: root.gymId,
      owner: root.owner, participants: root.participants,
      createdAt: root.createdAt, updatedAt: root.updatedAt,
      plan: root.plan.at(start, start.add(root.plan.estimatedDuration)),
    );
  }
}

class DemoTogetherRepository implements TogetherRepository {
  DemoTogetherRepository(this._social);
  final DemoSocialRepository _social;
  _DemoData get _data => DemoSocialRepository._data;
  _TogetherStore get _store => _data.together;
  @override
  String get userId => _social.userId;
  @override
  String get gymId => _social.gymId;
  @override
  Stream<void> get changes => _social.changes;

  bool _friends(String a, String b) =>
      _data.accounts[a]?.gymId == gymId && _data.accounts[b]?.gymId == gymId &&
      _data.memberships[a]?.isActive != false &&
      _data.memberships[b]?.isActive != false &&
      _data.relations[_social._pair(a, b)]?.status == FriendshipStatus.accepted;

  bool _visible(TogetherEvent e) => e.gymId == gymId &&
      e.participants.containsKey(userId) &&
      (e.owner == userId || _friends(e.owner, userId));

  TogetherEvent _view(TogetherEvent e) {
    if (!_visible(e)) throw SocialFailure.denied;
    return TogetherEvent(
      id: e.id, seriesId: e.seriesId, gymId: gymId, owner: e.owner,
      plan: e.plan, createdAt: e.createdAt, updatedAt: e.updatedAt,
      status: e.status, startedAt: e.startedAt, timeChangedAt: e.timeChangedAt,
      participants: {
        for (final p in e.participants.entries)
          if (p.key == userId || (_social._reachable(p.key) &&
              (p.key == e.owner || _friends(e.owner, p.key)))) p.key: p.value,
      },
    );
  }

  @override
  Future<bool> canInvite(String peerId) async {
    _social._check();
    return _friends(userId, peerId) && _social._reachable(peerId);
  }

  void _requireGuest(String id, Iterable<String> members) {
    if (!_friends(userId, id) || !_social._reachable(id)) {
      throw SocialFailure.denied;
    }
    if (members.contains(id)) throw SocialFailure.duplicate;
    for (final other in members) {
      if (_data.relations[_social._pair(other, id)]?.status ==
          FriendshipStatus.blocked) {
        throw SocialFailure.denied;
      }
    }
  }

  @override
  Future<TogetherEvent> create(TogetherPlan plan, Set<String> guests) async {
    _social._check();
    plan.validate();
    if (plan.programId != null && !TrainingProgramTemplateMockData.getTemplates()
        .any((t) => t.id == plan.programId &&
            (t.program.gymId == null || t.program.gymId == gymId))) {
      throw SocialFailure.denied;
    }
    final members = {userId: Attendance.accepted};
    for (final id in guests) {
      _requireGuest(id, members.keys);
      members[id] = Attendance.pending;
    }
    final key = 'team_${++_store.sequence}';
    final now = DateTime.now();
    final event = TogetherEvent(
      id: '$key:0', seriesId: key, gymId: gymId, owner: userId, plan: plan,
      createdAt: now, updatedAt: now, participants: members,
    );
    _store.roots[key] = event;
    for (final peer in guests) {
      _notify(event, peer, NoticeKind.workoutInvitation);
    }
    _social._changed();
    return event;
  }

  @override
  Future<List<TogetherEvent>> between(DateTime from, DateTime until) async {
    _social._check();
    if (!until.isAfter(from) || until.difference(from) > const Duration(days: 93)) {
      throw TogetherFailure.invalidPlan;
    }
    final result = <TogetherEvent>[];
    void include(TogetherEvent e) {
      if (_visible(e) && e.plan.start.isBefore(until) && e.plan.end.isAfter(from)) {
        result.add(_view(e));
      }
    }
    for (final root in _store.roots.values) {
      if (!_visible(root) || _store.cancelled.containsKey(root.seriesId)) {
        continue;
      }
      final offset = from.difference(root.plan.start).inDays ~/ 7 - 1;
      var week = root.plan.weekly && offset > 0 ? offset : 0;
      for (var i = 0; i < 17; i++, week++) {
        if (!root.plan.weekly && week > 0) break;
        final id = '${root.seriesId}:$week';
        if (_store.overrides.containsKey(id)) continue;
        final event = _store.occurrence(id);
        if (event == null || !event.plan.start.isBefore(until)) break;
        include(event);
      }
    }
    for (final event in _store.overrides.values) {
      include(event);
    }
    result.sort((a, b) => a.plan.start.compareTo(b.plan.start));
    return List.unmodifiable(result);
  }

  @override
  Future<TogetherEvent> apply(String id, DateTime revision, TogetherAction action) async {
    // Synchronous compare-and-write section: no await between check and commit.
    _social._check();
    final e = _store.occurrence(id);
    if (e == null || !_visible(e)) throw SocialFailure.denied;
    if (revision != e.updatedAt) throw TogetherFailure.conflict;
    if (e.status == TogetherStatus.completed || e.status == TogetherStatus.cancelled) {
      throw SocialFailure.invalidTransition;
    }
    final owner = e.owner == userId;
    if (!owner && action is! RespondTogether && action is! LinkWorkout) {
      throw SocialFailure.denied;
    }
    final now = DateTime.now();
    final planned = e.status == TogetherStatus.planned;
    final members = Map.of(e.participants);
    final current = members[userId];
    void require(bool valid) {
      if (!valid) throw SocialFailure.invalidTransition;
    }
    late TogetherEvent next;
    switch (action) {
      case InviteFriend(:final peer):
        require(planned && now.isBefore(e.plan.start));
        _requireGuest(peer, members.keys);
        members[peer] = Attendance.pending;
        next = e.changed(members: members);
        _notify(next, peer, NoticeKind.workoutInvitation);
      case RespondTogether(:final response):
        require(!owner);
        if (response == Attendance.left) {
          require(current == Attendance.accepted);
        } else {
          require(planned && current == Attendance.pending &&
              now.isBefore(e.plan.start) &&
              (response == Attendance.accepted || response == Attendance.declined));
          if (response == Attendance.accepted &&
              members.values.where((v) => v == Attendance.accepted).length >=
                  e.plan.capacity) {
            throw TogetherFailure.full;
          }
        }
        members[userId] = response;
        next = e.changed(members: members);
        if (response == Attendance.accepted) {
          _notify(next, e.owner, NoticeKind.workoutAccepted);
        }
      case MoveTogether(:final start, :final end):
        require(planned && (start != e.plan.start || end != e.plan.end));
        final plan = e.plan.at(start, end)..validate();
        // Any time change invalidates the previous consent.
        members.updateAll((id, value) => id != userId && value == Attendance.accepted
            ? Attendance.pending : value);
        next = e.changed(schedule: plan, members: members);
        _broadcast(next, NoticeKind.workoutMoved);
      case CancelTogether(:final series):
        require(!members.containsValue(Attendance.completed));
        next = e.changed(state: TogetherStatus.cancelled);
        if (series) {
          require(e.plan.weekly);
          _store.cancelled[e.seriesId] = now;
          for (final other in _store.overrides.values.toList()) {
            if (other.seriesId != e.seriesId || other.id == id ||
                other.status != TogetherStatus.planned) {
              continue;
            }
            final cancelled = other.changed(state: TogetherStatus.cancelled);
            _store.overrides[other.id] = cancelled;
            _broadcast(cancelled, NoticeKind.workoutCancelled);
          }
          _broadcast(_store.roots[e.seriesId]!, NoticeKind.workoutCancelled);
        }
        _broadcast(next, NoticeKind.workoutCancelled);
      case StartTogether():
        require(planned && !now.isBefore(e.plan.start) && now.isBefore(e.plan.end));
        next = e.changed(state: TogetherStatus.started);
      case LinkWorkout(:final workoutId):
        require(e.status == TogetherStatus.started && current == Attendance.accepted);
        final workout = _social._session.workoutHistory.sessions
            .where((w) => w.id == workoutId).firstOrNull;
        final start = workout?.startedAt;
        final finish = workout?.finishedAt;
        if (workout == null || workout.status != WorkoutSessionStatus.completed ||
            workout.completedSetCount == 0 || start == null || finish == null ||
            !finish.isAfter(start) || finish.isAfter(now) ||
            start.isBefore(e.plan.start) || !start.isBefore(e.plan.end) ||
            finish.isBefore(e.startedAt!)) {
          throw TogetherFailure.notVerified;
        }
        final key = (gymId, userId, workoutId);
        if (_store.linked.containsKey(key)) {
          throw SocialFailure.duplicate;
        }
        _store.linked[key] = e.id;
        members[userId] = Attendance.completed;
        next = e.changed(members: members);
      case FinishTogether():
        final completed = members.values.where((v) => v == Attendance.completed).length;
        require(e.status == TogetherStatus.started &&
            (completed >= 2 || (completed == 1 && !now.isBefore(e.plan.end))));
        next = e.changed(state: TogetherStatus.completed);
    }
    _store.overrides[id] = next;
    _social._changed();
    return _view(next);
  }

  @override
  CompletedSocialResult? completedTeamWorkout(String id) {
    _social._check();
    final e = _store.overrides[id];
    if (e == null || !_visible(e) || e.status != TogetherStatus.completed ||
        e.participants[userId] != Attendance.completed) {
      return null;
    }
    final count = _view(e).participants.values
        .where((s) => s == Attendance.completed).length;
    if (count < 2) return null;
    return (id: id, gymId: gymId, accountId: _social._session.identity!.accountId,
        completedAt: e.updatedAt, participantCount: count);
  }

  void _broadcast(TogetherEvent event, NoticeKind kind) {
    for (final p in event.participants.entries) {
      if (p.key != userId && (p.value == Attendance.pending ||
          p.value == Attendance.accepted)) {
        _notify(event, p.key, kind);
      }
    }
  }

  void _notify(TogetherEvent event, String peer, NoticeKind kind) {
    if (!_friends(userId, peer) || !_data.settings[peer]!.notifyWorkouts) return;
    final entire = kind == NoticeKind.workoutCancelled &&
        _store.cancelled.containsKey(event.seriesId);
    final source = entire ? event.seriesId : event.id;
    final key = jsonEncode([source, userId, peer, kind.name,
      if (!entire) event.timeChangedAt?.microsecondsSinceEpoch]);
    _store.notices[key] = (
      gymId: gymId, sender: userId, recipient: peer, date: DateTime.now(),
      activityId: source, sourceId: key, kind: kind,
    );
  }

  // Only accepted occurrences need reminders. Recurring guests opt in
  // per date, so only the owner has implicit future acceptances.
  Iterable<TogetherEvent> _upcoming(DateTime now) sync* {
    for (final e in _store.overrides.values) {
      if (_visible(e) && e.activeFor(userId) && e.plan.start.isAfter(now)) {
        yield e;
      }
    }
    for (final root in _store.roots.values) {
      if (root.gymId != gymId || root.owner != userId ||
          _store.cancelled.containsKey(root.seriesId)) {
        continue;
      }
      final offset = now.difference(root.plan.start).inDays ~/ 7;
      var week = offset > 0 ? offset : 0;
      while (root.plan.weekly || week == 0) {
        final id = '${root.seriesId}:$week';
        week++;
        if (_store.overrides.containsKey(id)) continue;
        final event = _store.occurrence(id);
        if (event == null) break;
        if (event.plan.start.isAfter(now)) {
          yield event;
          break;
        }
      }
    }
  }

  static const _lead = Duration(minutes: 30);

  Duration? nextWake() {
    _social._check();
    if (!_data.settings[userId]!.notifyWorkouts) return null;
    final now = DateTime.now();
    DateTime? next;
    void consider(DateTime date) {
      if (date.isAfter(now) && (next == null || date.isBefore(next!))) {
        next = date;
      }
    }
    for (final event in _upcoming(now)) {
      consider(event.plan.start.subtract(_lead));
      consider(event.plan.start);
    }
    for (final n in _store.notices.values) {
      if (n.recipient != userId || n.gymId != gymId) continue;
      final event = _store.occurrence(n.activityId!);
      if (event != null) consider(event.plan.start);
    }
    return next?.difference(now);
  }

  Iterable<SocialNotice> notices() sync* {
    _social._check();
    if (!_data.settings[userId]!.notifyWorkouts) return;
    final now = DateTime.now();
    for (final event in _upcoming(now)) {
      final date = event.plan.start.subtract(_lead);
      if (date.isAfter(now)) continue;
      yield (
        gymId: gymId, sender: event.owner, recipient: userId,
        date: date, activityId: event.id,
        sourceId: '${event.id}:${event.plan.start.microsecondsSinceEpoch}',
        kind: NoticeKind.workoutReminder,
      );
    }
    for (final n in _store.notices.values) {
      if (n.gymId != gymId || n.recipient != userId || !_friends(userId, n.sender)) {
        continue;
      }
      if (n.kind == NoticeKind.workoutCancelled) {
        yield n;
        continue;
      }
      final e = _store.occurrence(n.activityId!);
      if (e == null || !_visible(e) || e.status != TogetherStatus.planned ||
          !e.plan.start.isAfter(DateTime.now()) ||
          (e.timeChangedAt?.isAfter(n.date) ?? false)) {
        continue;
      }
      if (n.kind == NoticeKind.workoutAccepted
          ? e.participants[n.sender] == Attendance.accepted
          : e.participants[userId] == Attendance.pending) {
        yield n;
      }
    }
  }
}
