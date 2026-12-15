import 'package:gymtactx/features/social/controller/social_controller.dart';
import 'package:gymtactx/features/social/data/demo_social_repository.dart';
import 'fixtures.dart';

void main() {
  test(
    'raw coach id is not an authenticated coach; never reuse demo for verified',
    () {
      expect(() => SocialService.demo(login(coach)), denied);
      final real = login()
        ..startVerified((
          accountId: member,
          gymId: AppSession.demoIdentity.gymId,
          memberId: 'member_001',
        ));
      expect(
        () => SocialService.verified(real, DemoSocialRepository(login())),
        denied,
      );
    },
  );

  test('stable pagination with equal timestamps and a private item', () async {
    final a = SocialService.demo(login());
    final b = SocialService.demo(login('antrenor'));
    final stamp = DateTime.now();
    for (var i = 0; i < 65; i++) {
      await a.publish(
        (event: SocialEvent.personalRecord, sourceId: 'page_$i', date: stamp),
        visibility: i == 27
            ? SocialVisibility.private
            : SocialVisibility.friends,
      );
    }
    final ids = <String>{};
    String? cursor;
    do {
      final page = await b.overview(cursor: cursor, limit: 9);
      expect(page.activities.length, lessThanOrEqualTo(9));
      for (final activity in page.activities) {
        expect(
          ids.add(activity.source.sourceId + activity.source.event.name),
          isTrue,
        );
      }
      cursor = page.nextCursor;
    } while (cursor != null);
    expect(ids.where((id) => id.startsWith('page_')), hasLength(64));
    expect(ids, isNot(contains('page_27personalRecord')));
  });
  test(
    'send, reciprocal duplicate, cancel, decline, accept, favorite, remove',
    () async {
      final a = SocialService.demo(login());
      final b = SocialService.demo(login(peer));
      final screen = SocialController(a);
      addTearDown(screen.dispose);
      await screen.refresh();
      await a.changeFriendship(peer, FriendshipStatus.pending);
      expect(
        (await b.overview()).relationships.any(
          (r) => r.sender == member && r.status == FriendshipStatus.pending,
        ),
        isTrue,
      );
      for (final op in [
        () => a.changeFriendship(peer, FriendshipStatus.pending),
        () => b.changeFriendship(member, FriendshipStatus.pending),
      ]) {
        await expectLater(op(), throwsA(SocialFailure.duplicate));
      }
      await expectLater(
        a.changeFriendship(peer, FriendshipStatus.accepted),
        throwsA(SocialFailure.invalidTransition),
      );
      await a.changeFriendship(peer, FriendshipStatus.cancelled);
      await a.changeFriendship(peer, FriendshipStatus.pending);
      await b.changeFriendship(member, FriendshipStatus.rejected);
      await a.changeFriendship(peer, FriendshipStatus.pending);
      await b.changeFriendship(member, FriendshipStatus.accepted);
      await Future<void>.delayed(Duration.zero);
      expect(screen.friends.any((r) => r.recipient == peer), isTrue);
      await a.manage(peer, FriendAction.favorite);
      expect((await a.overview()).favorites, contains(peer));
      expect((await b.overview()).favorites, isNot(contains(member)));
      await b.manage(member, FriendAction.remove);
      await Future<void>.delayed(Duration.zero);
      expect(screen.data!.favorites, isNot(contains(peer)));
      expect(screen.friends.any((r) => r.recipient == peer), isFalse);
    },
  );

  test(
    'reject self and enforce both sides of block, only blocker can undo',
    () async {
      final a = SocialService.demo(login());
      final b = SocialService.demo(login('user_003'));
      await expectLater(
        a.changeFriendship(member, FriendshipStatus.pending),
        denied,
      );
      await a.changeFriendship('user_003', FriendshipStatus.blocked);
      expect((await b.search('uye')), isEmpty);
      expect(
        (await a.overview()).notices.where((n) => n.sender == 'user_003'),
        isEmpty,
      );
      await expectLater(
        b.changeFriendship(member, FriendshipStatus.pending),
        denied,
      );
      await expectLater(b.manage(member, FriendAction.unblock), denied);
      await a.manage('user_003', FriendAction.unblock);
      expect(await b.search('uye'), hasLength(1));
      await b.changeFriendship(member, FriendshipStatus.pending);
    },
  );

  test(
    'cross gym directory, profile, friendship, reactions, invites, notices',
    () async {
      final local = login('antrenor');
      final other = login(foreign);
      final a = SocialService.demo(local);
      final b = SocialService.demo(other);
      expect(await a.search('deniz'), isEmpty);
      expect(await b.search(''), isEmpty);
      expect(
        (await a.overview()).people.any((p) => p.userId == foreign),
        isFalse,
      );
      await expectLater(
        a.changeFriendship(foreign, FriendshipStatus.pending),
        denied,
      );
      final activity = (await a.overview()).activities.first;
      await expectLater(b.react(activity, Motivation.fire), denied);
      await expectLater(b.reactionSummary(activity.id), denied);
      await expectLater(
        TogetherService.demo(local).create(
          meeting(DateTime.now().add(const Duration(days: 1))),
          guests: {foreign},
        ),
        denied,
      );
      await expectLater(
        BattleService.demo(
          local,
        ).create(challenge(BattleKind.team), {member, foreign}),
        denied,
      );
      final view = await b.overview();
      expect(view.activities, isEmpty);
      expect(view.notices, isEmpty);
      expect(
        other.notifications.notifications.where(
          (n) => n.id.startsWith('social:'),
        ),
        isEmpty,
      );
    },
  );

  test(
    'membership change, delayed result, logout and verified isolation',
    () async {
      final session = login();
      final service = SocialService.demo(session);
      final ui = SocialController(service);
      await ui.refresh();
      expect(ui.data!.me.userId, member);
      final pending = service.search('');
      session.start((
        accountId: 'uye',
        memberId: 'member_001',
        gymId: 'gym_002',
      ));
      await expectLater(pending, throwsA(SocialFailure.expiredSession));
      expect(ui.data, isNull);
      expect(() => SocialService.demo(session), denied);
      session.start((accountId: 'uye', memberId: 'member_001', gymId: ''));
      expect(() => SocialService.demo(session), denied);
      session.startVerified(AppSession.demoIdentity);
      expect(() => SocialService.demo(session), denied);
      session.startDemo('antrenor');
      expect((await SocialService.demo(session).overview()).me.userId, coach);
      expect(
        session.notifications.notifications.where(
          (n) => n.id.startsWith('social:'),
        ),
        isEmpty,
      );
      session.end();
      expect(ui.results, isEmpty);
      ui.dispose();
    },
  );

  test('dispose cancels pending search and refresh', () async {
    final c = SocialController(SocialService.demo(login()));
    c.search('uye');
    final job = c.refresh();
    c.dispose();
    await job;
    expect(c.data, isNull);
    expect(c.results, isEmpty);
  });
}
