import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_adherence_analyzer.dart';
import 'package:gymtactx/features/calendar/model/scheduled_workout.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/program/model/training_program.dart';
import 'package:gymtactx/features/workout/model/workout_exercise.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';
import 'package:gymtactx/features/workout/model/workout_set.dart';

void main() {
  final now = DateTime.utc(2026, 6, 20, 12);
  DateTime day(int age) => now.subtract(Duration(days: age));
  Exercise movement(int sets) => Exercise(
    id: 'bench',
    name: 'Bench',
    category: ExerciseCategory.strength,
    setCount: sets,
  );
  AthletePlanEntry plan(
    int age, {
    int sets = 2,
    String? link,
    bool rest = false,
    bool historical = true,
    WorkoutStatus status = WorkoutStatus.completed,
    String member = 'm',
  }) => AthletePlanEntry(
    occurrenceId: 'day$age',
    historical: historical,
    sessionId: link,
    restDay: rest,
    program: TrainingProgram(
      id: 'v$sets',
      memberId: member,
      gymId: 'g',
      name: 'Plan',
      trainerName: 'Trainer',
      durationWeeks: 4,
      exercises: [movement(sets)],
    ),
    scheduled: ScheduledWorkout(
      date: day(age),
      title: 'Training',
      category: ExerciseCategory.strength,
      exercises: [movement(sets)],
      estimatedMinutes: 45,
      status: status,
    ),
  );
  WorkoutSession actual(int age, int count, {bool free = false}) =>
      WorkoutSession(
        id: 's$age',
        title: 'Training',
        type: free ? WorkoutSessionType.free : WorkoutSessionType.planned,
        status: WorkoutSessionStatus.completed,
        exercises: [
          WorkoutExercise(
            exercise: movement(2),
            recommendedSetCount: 2,
            recommendedRepetitions: 6,
            recommendedWeight: 50,
            sets: List.generate(
              count,
              (_) => WorkoutSet(isCompleted: true, weight: 50, repetitions: 6),
            ),
          ),
        ],
      )..finishedAt = day(age);
  AdherenceReport analyze(
    List<AthletePlanEntry> schedule,
    List<WorkoutSession> sessions, {
    bool complete = true,
  }) => const AthleteAdherenceAnalyzer().analyze(
    memberId: 'm',
    gymId: 'g',
    reference: now,
    sessions: sessions,
    schedule: schedule,
    historyComplete: complete,
  );

  test(
    'Planned, partial and missed, excluding future, rest, free and pending today',
    () {
      final entry = plan(5, link: 's5');
      final report = analyze(
        [
          entry,
          entry,
          plan(4, link: 's4'),
          plan(3, status: WorkoutStatus.missed),
          plan(2, rest: true),
          plan(-2),
          plan(0, status: WorkoutStatus.planned),
          plan(6, member: 'other'),
        ],
        [actual(5, 3), actual(4, 1), actual(1, 3, free: true)],
      );
      expect(report.total.planned, 3);
      expect(report.total.completed, 1);
      expect(report.total.partial, 1);
      expect(report.total.missed, 1);
      expect(report.total.plannedSets, 6);
      expect(report.total.completedSets, 3);
      expect(report.total.attendancePercent, closeTo(100 / 3, 1e-8));
      expect(report.total.setPercent, 50);
      expect(report.sinceLastWorkout, const Duration(days: 1));
    },
  );

  test(
    'Historical prescriptions and period comparisons survive program changes',
    () {
      final report = analyze(
        [
          plan(32, status: WorkoutStatus.missed),
          plan(9, status: WorkoutStatus.missed),
          plan(3, link: 's3', sets: 1),
          plan(1, link: 's1', sets: 3),
        ],
        [actual(3, 1), actual(1, 3)],
      );
      expect(report.total.longestStreak, 2);
      expect(report.weekly.current.plannedSets, 4);
      expect(report.weekly.attendanceChangePoints, 100);
      expect(report.weekly.setChangePoints, 100);
      expect(report.monthly.attendanceChangePoints, closeTo(200 / 3, 1e-8));
    },
  );

  test(
    'Missing historical plan, unlinked workouts and free sessions suppress rates',
    () {
      for (final entry in [
        plan(2, historical: false),
        plan(2),
        plan(2, link: 's2'),
      ]) {
        final result = analyze([entry], [actual(2, 2, free: true)]);
        expect(result.total.attendancePercent, isNull);
        expect(result.total.setPercent, isNull);
        expect(result.total.unresolved, 1);
      }
      expect(
        analyze([], [], complete: false).total.limits,
        contains(AdherenceLimit.incompleteHistory),
      );
    },
  );

  test('One workout cannot satisfy two prescriptions', () {
    final report = analyze(
      [plan(3, link: 's2'), plan(2, link: 's2')],
      [actual(2, 4)],
    );
    expect(report.total.completed, 0);
    expect(report.total.attendancePercent, isNull);
    expect(report.total.limits, contains(AdherenceLimit.ambiguousMatch));
  });
}
