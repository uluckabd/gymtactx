import '../../auth/session/app_session.dart';
import '../../members/model/gym_member.dart';
import '../../members/model/member_link_code.dart';
import '../model/gym_invite.dart';
import '../service/story_export.dart';

/// Server implementations must bind the actor to authenticated membership,
/// check issuer authority and blocks again on every operation, generate and
/// validate codes server-side, and throttle by actor, network and code.
/// Atomically enforce expiry, revocation, capacity and unique (invite, account).
/// A lookup, copied code or redirect never consumes a use.
abstract interface class InviteRepository {
  String get userId;
  String get gymId;
  SessionKind get origin;
  Stream<void> get changes;
  Future<bool> mayIssue(InviteRequest request);
  Future<GymInvite> create(InviteRequest request);
  Future<List<GymInvite>> mine();
  Future<void> cancel(String id);
  Future<InviteReceipt> redeem(String code);
  Future<void> requestFriendship(String redeemedInviteId);
}

/// For unauthenticated registration, keep only an opaque pending attribution.
/// Resolve self-referrals and repeats against the actual account on commit.
/// No personal details or inviter identity are returned by this boundary.
abstract interface class InviteRegistrationGateway {
  Future<String> reserveForRegistration(String code);
  Future<void> accountCommitted(String reservation, String registrationEventId);
}

/// Trusted reconciliation only. Fetch committed records from the existing
/// registration and coach linkage flow, not a form submission. The server
/// must correlate the account, gym, assigned coach and source event IDs.
/// Neither an invite code nor an unused MemberLinkCode is a verified link.
abstract interface class InviteMembershipGateway {
  /// Hand off to the normal coach registration / MemberLinkCode workflow.
  /// A referral must never create, consume or replace a membership code.
  Future<void> beginCoachReferral(String attributionId);
  Future<void> reconcile(String attributionId, String membershipEventId);
  Future<GuestGrant?> approvedGuestGrant(String approvalId);
  Future<void> reconcileVisit(String attributionId, String visitEventId);
}

/// No issuing, payment, discount or extension API. A future server must
/// verify campaign dates, gym approval and evidence, then insert once under
/// a UNIQUE(gymId, inviteId, beneficiaryId) constraint.
abstract interface class ReferralRewardEligibility {
  Future<bool> recordOnce(RewardKey key, ReferralCampaign campaign,
      String verifiedEventId);
}

abstract interface class InviteDestinations implements StoryAppLinks {
  Uri? registrationLink(String code);
  String? codeFromTrustedDeepLink(Uri incoming);
}

/// Project an already consumed member link into anonymous referral data.
/// A pre-existing membership must not count as a new conversion.
Referral reconcileMemberLink({
  required GymInvite invite,
  required Referral prior,
  required GymMember member,
  required MemberLinkCode link,
  required String registeredUserId,
  required DateTime now,
  DateTime? activationEventAt,
  DateTime? guestConversionEventAt,
}) {
  final linked = link.usedAt;
  final membership = member.membership;
  final coach = invite.kind == InviteKind.athlete;
  if (invite.origin != SessionKind.verified || !member.isAccountLinked ||
      link.code == invite.code || link.code.startsWith('DEMO-') ||
      prior.usedAt.isBefore(invite.createdAt) ||
      !prior.usedAt.isBefore(invite.expiresAt) ||
      (invite.cancelledAt != null && !prior.usedAt.isBefore(invite.cancelledAt!)) ||
      (prior.registeredAt?.isBefore(prior.usedAt) ?? false) ||
      member.userId != registeredUserId || registeredUserId == invite.creatorId ||
      member.gymId != invite.gymId || link.gymId != invite.gymId ||
      membership.gymId != invite.gymId || membership.memberId != member.id ||
      link.memberId != member.id || linked == null || link.isRevoked ||
      linked.isBefore(link.createdAt) || !linked.isBefore(link.expiresAt) ||
      linked.isBefore(prior.registeredAt ?? prior.usedAt) || linked.isAfter(now) ||
      (coach && member.coachId != invite.creatorId)) {
    throw InviteFailure.denied;
  }
  final active = membership.isActive;
  // A scheduled membership start is not an activation event.
  final activated = prior.activatedAt ?? activationEventAt;
  if (activationEventAt != null && (!active || activationEventAt.isBefore(linked) ||
      activationEventAt.isBefore(membership.startDate) ||
      !activationEventAt.isBefore(membership.endDate) ||
      activationEventAt.isAfter(now))) {
    throw InviteFailure.denied;
  }
  if (guestConversionEventAt != null &&
      (invite.kind != InviteKind.guest || prior.visit != GuestVisit.attended ||
          activated == null || guestConversionEventAt.isBefore(activated) ||
          guestConversionEventAt.isAfter(now))) {
    throw InviteFailure.denied;
  }
  return Referral(
    usedAt: prior.usedAt,
    registeredAt: prior.registeredAt,
    gymVerifiedAt: prior.gymVerifiedAt ?? linked,
    activatedAt: activated,
    coachLinkedAt: coach ? prior.coachLinkedAt ?? linked : null,
    activeCoachLink: coach && active,
    visit: prior.visit,
    convertedAt: prior.convertedAt ?? guestConversionEventAt,
  );
}
