import 'package:gymtactx/features/athlete_intelligence/controller/athlete_controller.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_adherence_analyzer.dart';
import 'package:gymtactx/features/auth/data/demo_account.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/calendar/model/scheduled_workout.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/members/data/gym_member_mock_data.dart';
import 'package:gymtactx/features/members/model/gym_member.dart';
import 'package:gymtactx/features/program/model/training_program.dart';
import 'package:gymtactx/features/workout/data/workout_history_store.dart';
import 'package:gymtactx/features/workout/model/workout_exercise.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/model/workout_set.dart';

abstract interface class CoachAthleteRepository {
  AppSession get session;
  bool get active;
  List<GymMember> get members;
  bool allows(GymMember member);
  AthleteController open(GymMember member);
}

final class CoachAthleteDemoRepository implements CoachAthleteRepository {
  CoachAthleteDemoRepository(this.session, this.gymId, this.coachId)
    : generation = session.generation;
  @override
  final AppSession session;
  final String gymId, coachId;
  final int generation;
  @override
  bool get active =>
      session.isCurrent(generation) &&
      session.kind == SessionKind.demo &&
      session.identity?.gymId == gymId &&
      gymId == AppSession.demoIdentity.gymId &&
      coachId == DemoAccount.coachId &&
      DemoAccount.find(session.identity?.accountId ?? '')?.role ==
          DemoAccountRole.coach;
  late final _members = GymMemberMockData.getMembers(gymId, coachId);
  @override
  List<GymMember> get members =>
      active ? List.unmodifiable(_members) : const [];
  @override
  bool allows(GymMember m) =>
      active &&
      m.gymId == gymId &&
      m.coachId == coachId &&
      _members.any((x) => x.id == m.id);
  @override
  AthleteController open(GymMember member) {
    if (!allows(member)) throw StateError('Not assigned');
    final index = _members.indexWhere((m) => m.id == member.id);
    final store = WorkoutHistoryStore();
    final plans = <AthletePlanEntry>[];
    final calendar = <DateTime, ScheduledWorkout>{};
    final movement = Exercise(
      id: ExerciseCatalog.benchPress.id,
      name: ExerciseCatalog.benchPress.name,
      category: ExerciseCategory.strength,
      muscleGroup: MuscleGroup.chest,
      setCount: 3,
    );
    final program = TrainingProgram(
      name: movement.name,
      trainerName: coachId,
      durationWeeks: 12,
      gymId: gymId,
      memberId: member.id,
      exercises: [movement],
    );
    final today = DateTime.now();
    for (var i = index == 3 ? 1 : 19; i >= 0; i--) {
      final date = DateTime(today.year, today.month, today.day - 1 - 4 * i);
      final missed = index == 4 && i < 7 && i.isEven;
      final partial = index == 4 && i == 1;
      final scheduled = ScheduledWorkout(
        date: date,
        title: movement.name,
        category: movement.category,
        exercises: [movement],
        estimatedMinutes: 45,
        status: missed ? WorkoutStatus.missed : WorkoutStatus.completed,
      );
      calendar[date] = scheduled;
      final id = '${member.id}-$i';
      plans.add(
        AthletePlanEntry(
          occurrenceId: id,
          program: program,
          scheduled: scheduled,
          historical: true,
          sessionId: missed ? null : id,
        ),
      );
      if (missed) continue;
      final kg = switch (index) {
        0 => 90.0 - i * 1.5,
        1 => 65.0 + i * 1.25,
        2 => 80.0,
        4 => 75.0 - i * 0.5,
        _ => 60.0 + i % 3,
      };
      store.saveCompleted(
        WorkoutSession(
            id: id,
            title: movement.name,
            type: WorkoutSessionType.planned,
            status: WorkoutSessionStatus.completed,
            exercises: [
              WorkoutExercise(
                exercise: movement,
                recommendedSetCount: 3,
                recommendedRepetitions: 5,
                recommendedWeight: kg,
                sets: List.generate(
                  3,
                  (j) => WorkoutSet(
                    weight: kg,
                    repetitions: 5,
                    isCompleted: !partial || j == 0,
                  ),
                ),
              ),
            ],
          )
          ..startedAt = date.add(const Duration(hours: 9))
          ..finishedAt = date.add(const Duration(hours: 9, minutes: 45))
          ..elapsedDuration = const Duration(minutes: 45),
      );
    }
    return AthleteController.demo(
      session: session,
      store: store,
      memberId: member.id,
      plans: plans,
      calendar: calendar,
      authorized: () => allows(member),
      goals: {movement.id: 115},
    );
  }
}
