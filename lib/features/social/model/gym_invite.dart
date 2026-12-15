import '../../auth/session/app_session.dart';
import '../../members/data/member_link_code_generator.dart';

enum InviteKind { friend, athlete, membership, guest }
enum InviteStatus { active, expired, used, cancelled }
enum ReferralStage { created, used, registered, gymVerified, membershipActivated }
enum GuestApproval { pending, approved, rejected, revoked }
enum GuestVisit { pending, attended, cancelled }
enum InviteReward { guestWorkout, membershipDiscount, groupClass, badge }

enum InviteFailure implements Exception {
  invalid, denied, unavailable, rateLimited, expiredSession,
}

class InviteRequest {
  const InviteRequest(this.kind, {
    this.validity = MemberLinkCodeGenerator.validityDuration,
    this.limit = 1,
    this.campaignId,
    this.approvalId,
  });

  final InviteKind kind;
  final Duration validity;
  final int limit;
  final String? campaignId, approvalId;

  void validate() {
    if (limit < 1 || validity <= Duration.zero ||
        campaignId?.trim().isEmpty == true ||
        (kind == InviteKind.guest && (approvalId ?? '').trim().isEmpty) ||
        (kind != InviteKind.guest && approvalId != null)) {
      throw InviteFailure.invalid;
    }
  }
}

/// An approval is a prerequisite for issuing an invitation, never a door pass.
typedef GuestGrant = ({
  String approvalId, String gymId, String issuerId, GuestApproval approval,
  DateTime validUntil, int visitLimit, int visitsUsed,
});

/// One anonymous attribution per distinct redeemer. Missing timestamps are
/// unknown, not inferred from the current membership or account state.
class Referral {
  const Referral({
    required this.usedAt,
    this.registeredAt,
    this.gymVerifiedAt,
    this.activatedAt,
    this.coachLinkedAt,
    this.activeCoachLink = false,
    this.visit,
    this.convertedAt,
  });

  final DateTime usedAt;
  final DateTime? registeredAt, gymVerifiedAt, activatedAt, coachLinkedAt;
  final bool activeCoachLink;
  final GuestVisit? visit;
  final DateTime? convertedAt;

  Map<ReferralStage, DateTime> get events => {
    ReferralStage.used: usedAt,
    if (registeredAt != null) ReferralStage.registered: registeredAt!,
    if (gymVerifiedAt != null) ReferralStage.gymVerified: gymVerifiedAt!,
    if (activatedAt != null) ReferralStage.membershipActivated: activatedAt!,
  };
}

class GymInvite {
  GymInvite({
    required this.id, required this.code, required this.creatorId,
    required this.creatorRole, required this.gymId, required this.kind,
    required this.createdAt, required this.expiresAt, required this.limit,
    required this.origin, required Iterable<Referral> referrals,
    this.campaignId, this.cancelledAt, this.guest,
  }) : referrals = List.unmodifiable(referrals);

  final String id, code, creatorId, gymId;
  // Display-only role from the issuer directory. Never an authorization input.
  final String creatorRole;
  final InviteKind kind;
  final SessionKind origin;
  final DateTime createdAt, expiresAt;
  final DateTime? cancelledAt;
  final int limit;
  final String? campaignId;
  final GuestGrant? guest;
  final List<Referral> referrals;

  Duration get validity => expiresAt.difference(createdAt);
  int get uses => referrals.length;
  int count(ReferralStage stage) => stage == ReferralStage.created
      ? 1 : referrals.where((r) => r.events.containsKey(stage)).length;
  int get linkedAthletes => referrals.where((r) => r.coachLinkedAt != null).length;
  int get activeAthletes => referrals.where((r) =>
      r.coachLinkedAt != null && r.activeCoachLink).length;

  InviteStatus get status {
    final now = DateTime.now();
    final grant = guest;
    if (cancelledAt != null || (kind == InviteKind.guest &&
        (grant == null || grant.approval != GuestApproval.approved ||
            grant.gymId != gymId || grant.issuerId != creatorId))) {
      return InviteStatus.cancelled;
    }
    if (uses >= limit || (grant != null && grant.visitsUsed >= grant.visitLimit)) {
      return InviteStatus.used;
    }
    if (!now.isBefore(expiresAt) ||
        (grant != null && !now.isBefore(grant.validUntil))) {
      return InviteStatus.expired;
    }
    return InviteStatus.active;
  }
}

/// Only these fields may leave the app. No contact or membership metadata.
typedef InviteShare = ({String code, Uri? link, bool demo});
typedef InviteReceipt = ({String inviteId, InviteKind kind, SessionKind origin});

typedef ReferralCampaign = ({
  String id, String gymId, ReferralStage requiredStage, InviteReward reward,
  DateTime start, DateTime end,
});

/// Unique across campaign changes, retries and reward types.
typedef RewardKey = ({String gymId, String inviteId, String beneficiaryId});
