import 'package:gymtactx/features/workout/controller/workout_controller.dart';
import 'package:gymtactx/features/workout/data/workout_mock_data.dart';
import 'fixtures.dart';

void main() {
  for (final cancel in [false, true]) {
    test('controller start, commit or cancel $cancel', () async {
      final user = login();
      final viewer = SocialService.demo(login('antrenor'));
      final workout = createSampleWorkout();
      final c = WorkoutController(session: workout);
      user.social!.bind(c);
      addTearDown(() {
        user.social!.unbind(c);
        c.dispose();
      });
      Future<List<SocialEvent>> events() async => (await viewer.overview())
          .activities
          .where((a) => a.source.sourceId == workout.id)
          .map((a) => a.source.event)
          .toList();
      c.startWorkout();
      expect(await events(), [SocialEvent.workoutStarted]);
      if (cancel) {
        c.cancelWorkout();
        expect(
          () => user.workoutHistory.saveCompleted(workout),
          throwsStateError,
        );
        expect(await events(), isEmpty);
      } else {
        c.toggleSetCompletion(0);
        expect(c.finishWorkout(), isTrue);
        expect(await events(), isEmpty);
        user.workoutHistory.saveCompleted(workout);
        expect(await events(), [SocialEvent.workoutCompleted]);
      }
    });
  }

  test('dedup, stale starts, pagination and reaction replacement', () async {
    final a = SocialService.demo(login());
    final b = SocialService.demo(login('antrenor'));
    await a.publish((
      sourceId: 'old',
      event: SocialEvent.workoutStarted,
      date: DateTime.now().subtract(const Duration(hours: 7)),
    ));
    await a.publish(source('unique'));
    await expectLater(
      a.publish(source('unique')),
      throwsA(SocialFailure.duplicate),
    );
    final view = await b.overview();
    expect(
      view.activities.any((item) => item.source.sourceId == 'old'),
      isFalse,
    );
    final item = view.activities.singleWhere(
      (i) => i.source.sourceId == 'unique',
    );
    for (final reaction in Motivation.values) {
      await b.react(item, reaction);
      expect((await a.reactionSummary(item.id)).counts, {reaction: 1});
    }
    await b.react(item, null);
    expect((await a.reactionSummary(item.id)).counts, isEmpty);
    final first = await b.overview(limit: 1);
    final second = await b.overview(cursor: first.nextCursor);
    expect(second.activities, isNot(contains(first.activities.single)));
    expect(second.activities, isNotEmpty);
  });

  test(
    'favorite opt in, current privacy and block revoke feed and notices',
    () async {
      final a = SocialService.demo(login());
      final b = SocialService.demo(login('antrenor'));
      await b.manage(member, FriendAction.favorite);
      await a.publish(source('silent'));
      expect((await b.overview()).notices, isEmpty);
      await b.savePreferences(
        const SocialPreferences(
          visibility: SocialVisibility.gym,
          notifyFavorites: true,
        ),
      );
      await a.publish(source('favorite', SocialEvent.personalRecord));
      final item = (await b.overview()).activities.first;
      expect((await b.overview()).notices.single.activityId, item.id);
      await a.savePreferences(const SocialPreferences());
      expect((await b.overview()).activities, isEmpty);
      expect((await b.overview()).notices, isEmpty);
      await expectLater(a.publish(source('hidden')), denied);
      await a.savePreferences(
        const SocialPreferences(
          visibility: SocialVisibility.gym,
          shareStart: true,
          shareFinish: true,
          shareAchievements: true,
          receiveRequests: true,
        ),
      );
      await b.changeFriendship(member, FriendshipStatus.blocked);
      expect((await b.overview()).activities, isEmpty);
      await expectLater(b.react(item, Motivation.like), denied);
      await b.manage(member, FriendAction.unblock);
      await expectLater(
        a.changeFriendship(coach, FriendshipStatus.pending),
        denied,
      );
      await b.savePreferences(
        const SocialPreferences(
          visibility: SocialVisibility.gym,
          receiveRequests: true,
          shareStart: true,
          shareFinish: true,
          shareAchievements: true,
        ),
      );
      await a.changeFriendship(coach, FriendshipStatus.pending);
      await b.changeFriendship(member, FriendshipStatus.accepted);
    },
  );
}
