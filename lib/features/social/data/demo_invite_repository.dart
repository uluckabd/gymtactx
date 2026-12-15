part of 'demo_social_repository.dart';

class _InviteStore {
  final byId = <String, _DemoInvite>{};
  final byCode = <String, _DemoInvite>{};
  final attempts = <(String, String), List<DateTime>>{};
  final changes = StreamController<(String, String)>.broadcast();
  final random = Random.secure();
  int sequence = 0;

  String newCode() {
    // Deliberately outside the GTX membership-code namespace.
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    String code;
    do {
      final suffix = List.generate(10, (_) => chars[random.nextInt(chars.length)]);
      code = 'DEMO-${suffix.join()}';
    } while (byCode.containsKey(code));
    return code;
  }

  void throttle(String gym, String actor, DateTime now) {
    final recent = attempts.putIfAbsent((gym, actor), () => []);
    recent.removeWhere((t) => now.difference(t) >= const Duration(minutes: 1));
    if (recent.length >= 10) throw InviteFailure.rateLimited;
    recent.add(now);
  }
}

class _DemoInvite {
  _DemoInvite(this.id, this.code, this.creator, this.role, this.gym,
      this.request, this.created, this.expires);

  final String id, code, creator, gym;
  final SocialRole role;
  final InviteRequest request;
  final DateTime created, expires;
  DateTime? cancelled;
  final uses = <String, Referral>{};

  bool active(DateTime now) => cancelled == null && now.isBefore(expires) &&
      uses.length < request.limit;

  GymInvite snapshot() => GymInvite(
    id: id, code: code, creatorId: creator, creatorRole: role.name,
    gymId: gym, kind: request.kind, origin: SessionKind.demo,
    createdAt: created, expiresAt: expires, limit: request.limit,
    cancelledAt: cancelled, referrals: uses.values,
  );
}

class DemoInviteRepository implements InviteRepository {
  DemoInviteRepository(this._social);
  final DemoSocialRepository _social;
  _DemoData get _data => DemoSocialRepository._data;
  _InviteStore get _store => _data.invites;
  @override
  String get userId => _social.userId;
  @override
  String get gymId => _social.gymId;
  @override
  SessionKind get origin => SessionKind.demo;

  void _check() {
    _social._check();
    if (_data.accounts[userId]?.role == SocialRole.coach &&
        _social._session.demoRole != DemoAccountRole.coach) {
      throw InviteFailure.denied;
    }
  }

  bool _issuer(String id, InviteKind kind) {
    final account = _data.accounts[id];
    if (account == null || account.gymId != gymId) return false;
    return switch (kind) {
      InviteKind.friend => account.role == SocialRole.member &&
          _data.memberships[id]?.gymId == gymId &&
          _data.memberships[id]?.isActive == true,
      InviteKind.athlete => account.role == SocialRole.coach &&
          id == DemoAccount.coachId && gymId == AppSession.demoIdentity.gymId,
      InviteKind.guest || InviteKind.membership => false,
    };
  }

  @override
  Stream<void> get changes => _store.changes.stream
      .where((key) => key == (gymId, userId) &&
          _social._session.isCurrent(_social._generation))
      .map((_) { _check(); });

  bool _allowed(InviteRequest request) =>
      request.campaignId == null && _issuer(userId, request.kind);

  @override
  Future<bool> mayIssue(InviteRequest request) async {
    _check();
    request.validate();
    return _allowed(request);
  }

  @override
  Future<GymInvite> create(InviteRequest request) async {
    _check();
    request.validate();
    if (!_allowed(request)) throw InviteFailure.denied;
    final now = DateTime.now();
    final expires = now.add(request.validity);
    final id = 'demo_invite_${++_store.sequence}';
    final entry = _DemoInvite(id, _store.newCode(), userId,
        _data.accounts[userId]!.role, gymId, request, now, expires);
    _store.byId[id] = entry;
    _store.byCode[entry.code] = entry;
    _store.changes.add((gymId, userId));
    return entry.snapshot();
  }

  bool _owned(_DemoInvite entry) => entry.creator == userId &&
      entry.gym == gymId && _issuer(userId, entry.request.kind);

  @override
  Future<List<GymInvite>> mine() async {
    _check();
    return List.unmodifiable(_store.byId.values.where(_owned)
        .map((entry) => entry.snapshot()));
  }

  @override
  Future<void> cancel(String id) async {
    _check();
    final entry = _store.byId[id];
    final now = DateTime.now();
    if (entry == null || !_owned(entry) || !entry.active(now)) {
      throw InviteFailure.invalid;
    }
    entry.cancelled = now;
    _store.changes.add((gymId, userId));
  }

  bool _accessible(_DemoInvite entry) => entry.gym == gymId &&
      entry.creator != userId && _issuer(userId, InviteKind.friend) &&
      _issuer(entry.creator, entry.request.kind) &&
      _social._reachable(entry.creator);

  @override
  Future<InviteReceipt> redeem(String code) async {
    _check();
    final now = DateTime.now();
    _store.throttle(gymId, userId, now);
    final entry = _store.byCode[code.trim().toUpperCase()];
    // Use the same failure for unknown, blocked, cross-gym and spent codes.
    if (entry == null || !_accessible(entry) || !entry.active(now) ||
        entry.uses.containsKey(userId)) {
      throw InviteFailure.invalid;
    }
    // An existing demo account proves only a use, never a new registration.
    entry.uses[userId] = Referral(usedAt: now);
    _store.changes.add((gymId, entry.creator));
    return (inviteId: entry.id, kind: entry.request.kind, origin: origin);
  }

  @override
  Future<void> requestFriendship(String redeemedInviteId) async {
    _check();
    final entry = _store.byId[redeemedInviteId];
    if (entry == null || !_accessible(entry) || entry.cancelled != null ||
        entry.request.kind != InviteKind.friend || !entry.uses.containsKey(userId)) {
      throw InviteFailure.denied;
    }
    // A consumed referral identifies the peer only. Normal graph permissions,
    // visibility, duplicate and request preferences still apply.
    await _social.changeFriendship(entry.creator, FriendshipStatus.pending);
    _check();
  }
}
