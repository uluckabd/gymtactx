import '../../auth/session/app_session.dart';
import '../../calendar/data/calendar_mock_data.dart';
import '../../calendar/model/scheduled_workout.dart';
import '../model/gym_together.dart';

typedef TogetherSlot = ({String eventId, ScheduledWorkout workout});
typedef OpeningCheck = bool? Function(String gymId, DateTime start, DateTime end);

class TogetherCalendar {
  const TogetherCalendar({required this.personal, this.isOpen});

  factory TogetherCalendar.demo() {
    final calendar = createSampleWorkouts(DateTime.now());
    return TogetherCalendar(personal: () => calendar, isOpen: _demoHours);
  }

  final Iterable<ScheduledWorkout> Function() personal;
  final OpeningCheck? isOpen;

  // MyGymPage's weekday, Saturday and Sunday hours apply only to the demo gym.
  static bool? _demoHours(String gym, DateTime start, DateTime end) {
    if (gym != AppSession.demoIdentity.gymId) return null;
    final (open, close) = switch (start.weekday) {
      DateTime.saturday => (9, 22),
      DateTime.sunday => (10, 20),
      _ => (7, 23),
    };
    DateTime at(int hour) => DateTime(start.year, start.month, start.day, hour);
    return !start.isBefore(at(open)) && !end.isAfter(at(close));
  }

  /// View projection, never inserted into the personal history or calendar.
  Iterable<TogetherSlot> slots(Iterable<TogetherEvent> events, String user) sync* {
    for (final event in events) {
      if (!event.activeFor(user)) continue;
      final p = event.plan;
      yield (
        eventId: event.id,
        workout: ScheduledWorkout(
          date: p.start, title: p.title, category: p.category,
          estimatedMinutes: p.estimatedDuration.inMinutes,
          status: WorkoutStatus.planned, exercises: const [],
        ),
      );
    }
  }

  Set<PlanWarning> check(String gym, String user, TogetherPlan plan,
      Iterable<TogetherEvent> events, {String? except}) {
    final warnings = <PlanWarning>{};
    bool overlaps(DateTime start, DateTime end) =>
        plan.start.isBefore(end) && plan.end.isAfter(start);
    if (isOpen?.call(gym, plan.start, plan.end) == false) {
      warnings.add(PlanWarning.outsideHours);
    }
    for (final item in personal()) {
      if (item.status != WorkoutStatus.planned) continue;
      final start = item.date.toLocal();
      if (start == DateTime(start.year, start.month, start.day) ||
          item.estimatedMinutes <= 0) {
        if (overlaps(start, DateTime(start.year, start.month, start.day + 1))) {
          warnings.add(PlanWarning.unspecifiedTime);
        }
      } else if (overlaps(start, start.add(Duration(minutes: item.estimatedMinutes)))) {
        warnings.add(PlanWarning.overlap);
      }
    }
    for (final event in events) {
      if (event.id != except && event.activeFor(user) &&
          overlaps(event.plan.start, event.plan.end)) {
        warnings.add(PlanWarning.overlap);
      }
    }
    return Set.unmodifiable(warnings);
  }
}
