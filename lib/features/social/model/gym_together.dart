import '../../program/model/exercise.dart';

enum TogetherStatus { planned, started, completed, cancelled }
enum Attendance { pending, accepted, declined, left, completed }
enum PlanWarning { overlap, unspecifiedTime, outsideHours }
enum TogetherFailure { invalidPlan, full, notVerified, conflict }

/// Each weekly slot has a stable series ID. Only changed occurrences are saved.
class TogetherPlan {
  const TogetherPlan({
    required this.title,
    required this.start,
    required this.end,
    required this.category,
    required this.capacity,
    this.description,
    this.programId,
    this.weekly = false,
  });

  final String title;
  final String? description, programId;
  final DateTime start, end;
  final ExerciseCategory category;
  final int capacity;
  final bool weekly;
  Duration get estimatedDuration => end.difference(start);

  TogetherPlan at(DateTime from, DateTime until) => TogetherPlan(
    title: title, description: description, programId: programId,
    category: category, capacity: capacity, weekly: weekly,
    start: from, end: until,
  );

  void validate() {
    if (title.trim().isEmpty || capacity < 2 ||
        start.isUtc || end.isUtc || estimatedDuration.inMinutes < 1 ||
        estimatedDuration > const Duration(days: 1) ||
        start.isBefore(DateTime.now()) || programId?.trim().isEmpty == true) {
      throw TogetherFailure.invalidPlan;
    }
  }
}

class TogetherEvent {
  TogetherEvent({
    required this.id,
    required this.seriesId,
    required this.owner,
    required this.gymId,
    required this.plan,
    required this.createdAt,
    required this.updatedAt,
    required Map<String, Attendance> participants,
    this.status = TogetherStatus.planned,
    this.timeChangedAt,
    this.startedAt,
  }) : participants = Map.unmodifiable(participants);

  final String id, seriesId, owner, gymId;
  final TogetherPlan plan;
  final DateTime createdAt, updatedAt;
  final DateTime? timeChangedAt, startedAt;
  final TogetherStatus status;
  final Map<String, Attendance> participants;

  bool activeFor(String user) =>
      (status == TogetherStatus.planned || status == TogetherStatus.started) &&
      (participants[user] == Attendance.accepted ||
          participants[user] == Attendance.completed);

  TogetherEvent changed({
    TogetherPlan? schedule,
    TogetherStatus? state,
    Map<String, Attendance>? members,
  }) {
    final now = DateTime.now();
    return TogetherEvent(
      id: id, seriesId: seriesId, owner: owner, gymId: gymId,
      createdAt: createdAt, updatedAt: now, plan: schedule ?? plan,
      participants: members ?? participants, status: state ?? status,
      timeChangedAt: schedule == null ? timeChangedAt : now,
      startedAt: state == TogetherStatus.started ? now : startedAt,
    );
  }
}

sealed class TogetherAction {
  const TogetherAction();
}
class InviteFriend extends TogetherAction {
  const InviteFriend(this.peer);
  final String peer;
}
class RespondTogether extends TogetherAction {
  const RespondTogether(this.response);
  final Attendance response;
}
class MoveTogether extends TogetherAction {
  const MoveTogether(this.start, this.end);
  final DateTime start, end;
}
class CancelTogether extends TogetherAction {
  const CancelTogether({this.series = false});
  final bool series;
}
class StartTogether extends TogetherAction {
  const StartTogether();
}
class FinishTogether extends TogetherAction {
  const FinishTogether();
}
class LinkWorkout extends TogetherAction {
  const LinkWorkout(this.workoutId);
  final String workoutId;
}

typedef PlanReview = ({TogetherEvent event, Set<PlanWarning> warnings});
