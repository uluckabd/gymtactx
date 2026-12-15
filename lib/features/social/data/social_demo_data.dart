part of 'demo_social_repository.dart';

int _activityOrder(SocialActivity a, SocialActivity b) {
  final time = b.source.date.compareTo(a.source.date);
  return time == 0 ? b.id.compareTo(a.id) : time;
}

typedef _Account = ({
  String userId,
  String username,
  String displayName,
  String? photoUrl,
  SocialRole role,
  String? gymId,
});

class _DemoData {
  final invites = _InviteStore();
  final battles = _BattleStore();
  final coaches = <String, String?>{};
  final together = _TogetherStore();
  final accounts = <String, _Account>{};
  final memberships = <String, GymMembership>{};
  final settings = <String, SocialPreferences>{};
  final relations = <(String, String, String), Friendship>{};
  // Index references only. Permissions are evaluated at read time.
  final timeline = <String, SplayTreeSet<SocialActivity>>{};
  final events = <String, SocialActivity>{};
  final changes = StreamController<String>.broadcast();
  final favorites = <(String, String, String)>{};
  final reactions = <String, Map<String, SocialReaction>>{};
  final inbox = <String, SocialNotice>{};
  final lastSent = <(String, String, String, NoticeKind), DateTime>{};
  final finished = <(String, String, String)>{};
  late final String memberId;

  _DemoData() {
    final gym = AppSession.demoIdentity.gymId;
    const coachId = DemoAccount.coachId;
    final coach = CoachProfileMockData.getProfile(coachId: coachId, gymId: gym);
    _register((
      userId: coach.id,
      username: DemoAccount.coachUsername,
      displayName: coach.fullName,
      photoUrl: coach.profileImageUrl,
      role: SocialRole.coach,
      gymId: coach.gymId,
    ));
    for (final member in GymMemberMockData.getMembers(gym, coachId)) {
      final id = member.userId;
      if (id == null || !member.membership.isActive) continue;
      memberships[id] = member.membership;
      coaches[id] = member.coachId;
      final primary = member.id == AppSession.demoIdentity.memberId;
      if (primary) memberId = id;
      _register((
        userId: id,
        username: primary ? 'uye' : id,
        displayName: member.fullName,
        photoUrl: member.profileImageUrl,
        role: SocialRole.member,
        gymId: member.gymId,
      ));
    }
    _register((
      userId: 'social_guest_002',
      username: 'deniz_002',
      displayName: 'Deniz',
      photoUrl: null,
      role: SocialRole.member,
      gymId: 'gym_002',
    ));

    _register((
      userId: 'social_member_007',
      username: 'ece_007',
      displayName: 'Ece',
      photoUrl: null,
      role: SocialRole.member,
      gymId: gym,
    ));

    final date = DateTime.now().subtract(const Duration(days: 1));
    void seed(String sender, String recipient, FriendshipStatus status) {
      SocialPolicy.requireGym(gym, accounts[sender]?.gymId);
      SocialPolicy.requireGym(gym, accounts[recipient]?.gymId);
      final pair = [sender, recipient]..sort();
      relations[(gym, pair.first, pair.last)] = (
        gymId: gym,
        sender: sender,
        recipient: recipient,
        status: status,
        requestedAt: date,
        updatedAt: date,
      );
    }

    seed(coachId, 'social_member_007', FriendshipStatus.accepted);
    seed(coachId, memberId, FriendshipStatus.accepted);
    seed('user_003', memberId, FriendshipStatus.pending);
    inbox['seed-request'] = (
      gymId: gym, sender: 'user_003', recipient: memberId,
      date: date, activityId: null, sourceId: 'seed-request',
      kind: NoticeKind.request,
    );
    seed(memberId, 'user_002', FriendshipStatus.blocked);
    for (final event in [
      SocialEvent.workoutStarted,
      SocialEvent.workoutCompleted,
      SocialEvent.personalRecord,
    ]) {
      add(gym, memberId, (
        event: event,
        sourceId: 'demo_session',
        date: date.add(Duration(hours: event.index + 1)),
      ), SocialVisibility.friends, null);
    }
  }

  void _register(_Account account) {
    if (accounts.containsKey(account.userId) ||
        accounts.values.any((a) =>
            a.username.toLowerCase() == account.username.toLowerCase())) {
      throw SocialFailure.duplicate;
    }
    accounts[account.userId] = account;
    settings[account.userId] = const SocialPreferences(
      visibility: SocialVisibility.gym,
      receiveRequests: true,
      shareStart: true,
      shareFinish: true,
      shareAchievements: true,

    );
  }

  SocialProfile profile(String id) {
    final account = accounts[id]!;
    final prefs = settings[id]!;
    return (
      userId: id,
      username: account.username,
      displayName: account.displayName,
      photoUrl: account.photoUrl,
      role: account.role,
      gymId: account.gymId,
      visibility: prefs.visibility,
      receiveRequests: prefs.receiveRequests,
    );
  }

  SocialActivity add(String gym, String author, SocialSource source,
      SocialVisibility visibility, String? recipient) {
    final id = jsonEncode([gym, author, source.event.name, source.sourceId]);
    if (events.containsKey(id)) throw SocialFailure.duplicate;
    final SocialActivity item = (
      id: id,
      gymId: gym,
      userId: author,
      source: source,
      visibility: visibility,
      recipient: recipient,
    );
    timeline.putIfAbsent(gym, () => SplayTreeSet(_activityOrder)).add(item);
    return events[id] = item;
  }
}
