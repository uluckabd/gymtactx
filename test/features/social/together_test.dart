import 'package:gymtactx/features/social/controller/together_controller.dart';
import 'package:gymtactx/features/social/service/gym_story_service.dart';
import 'package:gymtactx/features/social/model/gym_story.dart';
import 'package:gymtactx/product/theme/app_theme_type.dart';
import 'fixtures.dart';

void main() {
  test(
    'invitation, capacity, conflict, consent, decline, leave and series',
    () async {
      final a = TogetherService.demo(login('antrenor'));
      final b = TogetherService.demo(login());
      final c = TogetherService.demo(login(peer));
      final start = DateTime.now().add(const Duration(days: 10));
      final plan = meeting(start, weekly: true);
      final event = (await a.create(plan, guests: {member, peer})).event;
      final end = start.add(const Duration(days: 15));
      expect(await b.between(start, end), hasLength(3));
      expect(b.calendar.slots([event], member), isEmpty);
      await expectLater(
        a.apply(event, const InviteFriend(member)),
        throwsA(SocialFailure.duplicate),
      );
      await expectLater(b.apply(event, const CancelTogether()), denied);
      final accepted = (await b.apply(
        event,
        const RespondTogether(Attendance.accepted),
      )).event;
      expect(b.calendar.slots([accepted], member).single.eventId, event.id);
      expect(await b.preview(plan), contains(PlanWarning.overlap));
      await expectLater(
        c.apply(accepted, const RespondTogether(Attendance.accepted)),
        throwsA(TogetherFailure.full),
      );
      final moved = (await a.apply(
        accepted,
        MoveTogether(
          start.add(const Duration(hours: 1)),
          start.add(const Duration(hours: 2)),
        ),
      )).event;
      expect(moved.participants[member], Attendance.pending);
      expect(b.calendar.slots([moved], member), isEmpty);
      final declined = (await b.apply(
        moved,
        const RespondTogether(Attendance.declined),
      )).event;
      expect(b.calendar.slots([declined], member), isEmpty);
      final joined = (await c.apply(
        declined,
        const RespondTogether(Attendance.accepted),
      )).event;
      final left = (await c.apply(
        joined,
        const RespondTogether(Attendance.left),
      )).event;
      expect(left.participants[peer], Attendance.left);
      await a.apply(left, const CancelTogether());
      final future = (await a.between(
        start,
        end,
      )).where((e) => e.status == TogetherStatus.planned);
      expect(future, hasLength(2));
      await a.apply(future.first, const CancelTogether(series: true));
      expect(a.calendar.slots(await a.between(start, end), coach), isEmpty);
    },
  );

  test(
    'only own history can complete attendance, story exposes count only',
    () async {
      final owner = login();
      final guest = login('antrenor');
      final a = TogetherService.demo(owner);
      final b = TogetherService.demo(guest);
      final start = DateTime.now().add(const Duration(milliseconds: 450));
      final event = (await a.create(meeting(start), guests: {coach})).event;
      final accepted = (await b.apply(
        event,
        const RespondTogether(Attendance.accepted),
      )).event;
      await Future<void>.delayed(
        start.difference(DateTime.now()) + const Duration(milliseconds: 25),
      );
      final active = (await a.apply(accepted, const StartTogether())).event;
      final w = done(DateTime.now());
      owner.workoutHistory.saveCompleted(w);
      await expectLater(
        b.apply(active, LinkWorkout(w.id)),
        throwsA(TogetherFailure.notVerified),
      );
      final one = (await a.apply(active, LinkWorkout(w.id))).event;
      expect(one.participants[coach], Attendance.accepted);
      expect(a.completedTeamWorkout(one.id), isNull);
      final other = done(DateTime.now());
      guest.workoutHistory.saveCompleted(other);
      final both = (await b.apply(one, LinkWorkout(other.id))).event;
      await a.apply(both, const FinishTogether());
      final team = TogetherController(a);
      addTearDown(team.dispose);
      final story = GymStoryService(owner, team: team).build((
        kind: StoryKind.teamWorkout,
        id: one.id,
        recordId: null,
      ), StoryOptions(theme: AppThemeType.cyberPurple));
      expect(
        story.content.metrics.keys,
        unorderedEquals([StoryMetric.date, StoryMetric.teamSize]),
      );
      expect(story.content.metrics[StoryMetric.teamSize], 2);
    },
  );
}
