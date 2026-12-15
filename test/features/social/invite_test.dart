import 'package:gymtactx/features/social/model/gym_invite.dart';
import 'package:gymtactx/features/social/service/invite_service.dart';
import 'fixtures.dart';

void main() {
  test(
    'code and share do not imply registration, entry, membership or friendship',
    () async {
      final a = InviteService.demo(login());
      final user = login('user_003');
      final b = InviteService.demo(user);
      final invite = await a.create(
        const InviteRequest(InviteKind.friend, limit: 2),
      );
      final share = await a.prepareShare(invite.id);
      expect(share.link, isNull);
      expect(share.demo, isTrue);
      expect(share.code, startsWith('DEMO-'));
      expect((await a.mine()).firstWhere((i) => i.id == invite.id).uses, 0);
      await expectLater(a.redeem(share.code), throwsA(InviteFailure.invalid));
      await expectLater(
        InviteService.demo(login(foreign)).redeem(share.code),
        throwsA(InviteFailure.invalid),
      );
      final before = user.identity;
      final receipt = await b.redeem(share.code);
      await expectLater(b.redeem(share.code), throwsA(InviteFailure.invalid));
      expect(user.identity, before);
      expect(
        (await SocialService.demo(user).overview()).relationships.any(
          (r) => r.status == FriendshipStatus.accepted,
        ),
        isFalse,
      );
      final snapshot = (await a.mine()).singleWhere(
        (i) => i.id == receipt.inviteId,
      );
      expect(snapshot.count(ReferralStage.used), 1);
      expect(snapshot.count(ReferralStage.registered), 0);
      expect(snapshot.count(ReferralStage.membershipActivated), 0);
      expect(snapshot.guest, isNull);
      expect(snapshot.activeAthletes, 0);
      await expectLater(b.cancel(invite.id), throwsA(InviteFailure.invalid));
    },
  );

  test(
    'coach referral, use limit, guest approval and role restrictions',
    () async {
      final a = InviteService.demo(login('antrenor'));
      final b = InviteService.demo(login());
      final item = await a.create(const InviteRequest(InviteKind.athlete));
      final receipt = await b.redeem(item.code);
      expect((await a.mine()).first.status, InviteStatus.used);
      expect((await a.mine()).first.linkedAthletes, 0);
      await expectLater(
        b.requestFriendship(receipt),
        throwsA(InviteFailure.denied),
      );
      await expectLater(
        InviteService.demo(login('user_003')).redeem(item.code),
        throwsA(InviteFailure.invalid),
      );
      for (final kind in [
        InviteKind.membership,
        InviteKind.athlete,
        InviteKind.guest,
      ]) {
        await expectLater(
          b.create(
            InviteRequest(
              kind,
              approvalId: kind == InviteKind.guest ? 'forged' : null,
            ),
          ),
          throwsA(InviteFailure.denied),
        );
      }
    },
  );

  test(
    'expiry, cancellation and verified sessions reject demo invites',
    () async {
      final owner = login();
      final a = InviteService.demo(owner);
      final b = InviteService.demo(login('user_003'));
      final x = await a.create(const InviteRequest(InviteKind.friend));
      await a.cancel(x.id);
      await expectLater(b.redeem(x.code), throwsA(InviteFailure.invalid));
      final y = await a.create(
        const InviteRequest(
          InviteKind.friend,
          validity: Duration(milliseconds: 100),
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(y.status, InviteStatus.expired);
      await expectLater(b.redeem(y.code), throwsA(InviteFailure.invalid));
      owner.startVerified(AppSession.demoIdentity);
      expect(() => InviteService.demo(owner), denied);
      await expectLater(a.mine(), throwsA(InviteFailure.expiredSession));
    },
  );
}
