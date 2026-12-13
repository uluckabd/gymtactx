import 'package:gymtactx/features/athlete_intelligence/service/athlete_training_load_analyzer.dart';
import 'package:gymtactx/features/calendar/model/scheduled_workout.dart';
import 'package:gymtactx/features/program/model/training_program.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';

/// A dated copy of the prescription. A current template alone cannot prove history.
final class AthletePlanEntry {
  AthletePlanEntry({
    required this.occurrenceId,
    required TrainingProgram program,
    required ScheduledWorkout scheduled,
    required this.historical,
    this.sessionId,
    this.restDay = false,
  }) : memberId = program.memberId,
       gymId = program.gymId,
       programId = program.id,
       date = scheduled.date.toUtc(),
       status = scheduled.status,
       targets = Map.unmodifiable(_targets(scheduled));
  final String occurrenceId;
  final String? memberId, gymId, programId, sessionId;
  final bool historical, restDay;
  final DateTime date;
  final WorkoutStatus status;
  final Map<String, int> targets;
  static Map<String, int> _targets(ScheduledWorkout scheduled) {
    final result = <String, int>{};
    for (final e in scheduled.exercises) {
      if (e.id.trim().isEmpty || (e.setCount ?? 0) <= 0) return {};
      result[e.id] = (result[e.id] ?? 0) + e.setCount!;
    }
    return result;
  }
}

enum AdherenceLimit {
  missingHistory,
  ambiguousMatch,
  missingTargets,
  incompleteHistory,
}

typedef AdherencePeriod = ({
  int planned,
  int completed,
  int missed,
  int partial,
  int unresolved,
  int? plannedSets,
  int? completedSets,
  int longestStreak,
  double? attendancePercent,
  double? setPercent,
  Set<AdherenceLimit> limits,
});

final class AdherenceComparison {
  const AdherenceComparison(this.current, this.previous);
  final AdherencePeriod current, previous;
  double? get attendanceChangePoints =>
      _delta(current.attendancePercent, previous.attendancePercent);
  double? get setChangePoints =>
      _delta(current.setPercent, previous.setPercent);
  double? _delta(double? a, double? b) => a == null || b == null ? null : a - b;
}

typedef AdherenceReport = ({
  AdherencePeriod total,
  AdherenceComparison weekly,
  AdherenceComparison monthly,
  Duration? sinceLastWorkout,
});

final class AthleteAdherenceAnalyzer {
  const AthleteAdherenceAnalyzer();
  AdherenceReport analyze({
    required String memberId,
    required String? gymId,
    required DateTime reference,
    required List<WorkoutSession> sessions,
    required Iterable<AthletePlanEntry> schedule,
    required bool historyComplete,
  }) {
    final byId = {
      for (final s in sessions)
        if (!s.isFreeWorkout &&
            s.status == WorkoutSessionStatus.completed &&
            s.id.trim().isNotEmpty &&
            s.finishedAt != null &&
            !s.finishedAt!.isAfter(reference) &&
            s.startedAt?.isAfter(s.finishedAt!) != true)
          s.id: s,
    };
    final entries = <String, AthletePlanEntry>{};
    final conflicts = <String>{};
    for (final entry in schedule) {
      if (entry.memberId != memberId ||
          entry.gymId != gymId ||
          entry.restDay ||
          entry.date.isAfter(reference)) {
        continue;
      }
      final old = entries[entry.occurrenceId];
      if (old != null && !identical(old, entry)) {
        conflicts.add(entry.occurrenceId);
      }
      entries[entry.occurrenceId] = entry;
    }
    final ordered = entries.values.toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final links = <String, int>{};
    for (final entry in ordered) {
      if (entry.sessionId != null) {
        links.update(entry.sessionId!, (n) => n + 1, ifAbsent: () => 1);
      }
    }
    final today = utcDay(reference);
    final total = _Period(historyComplete),
        week = _Period(historyComplete),
        priorWeek = _Period(historyComplete),
        month = _Period(historyComplete),
        priorMonth = _Period(historyComplete);
    for (final entry in ordered) {
      final age = today.difference(utcDay(entry.date)).inDays;
      if (age == 0 &&
          entry.status == WorkoutStatus.planned &&
          entry.sessionId == null) {
        continue;
      }
      final actual = byId[entry.sessionId];
      final missed =
          entry.status == WorkoutStatus.missed && entry.sessionId == null;
      final problem = !entry.historical
          ? AdherenceLimit.missingHistory
          : entry.targets.isEmpty
          ? AdherenceLimit.missingTargets
          : entry.occurrenceId.trim().isEmpty ||
                conflicts.contains(entry.occurrenceId) ||
                (!missed &&
                    (actual == null ||
                        links[entry.sessionId] != 1 ||
                        entry.status == WorkoutStatus.missed))
          ? AdherenceLimit.ambiguousMatch
          : null;
      final expected = entry.targets.values.fold<int>(0, (a, b) => a + b);
      var done = 0;
      if (problem == null && actual != null) {
        final left = Map.of(entry.targets);
        for (final exercise in actual.exercises) {
          final id = exercise.exercise.id;
          final remaining = left[id] ?? 0;
          final count = exercise.completedSetCount.clamp(0, remaining);
          done += count;
          left[id] = remaining - count;
        }
      }
      final issue =
          problem ??
          (!missed && done == 0 ? AdherenceLimit.ambiguousMatch : null);
      for (final bucket in [
        total,
        if (age < 7) week else if (age < 14) priorWeek,
        if (age < 30) month else if (age < 60) priorMonth,
      ]) {
        bucket.add(expected, done, issue);
      }
    }
    return (
      total: total.value,
      weekly: AdherenceComparison(week.value, priorWeek.value),
      monthly: AdherenceComparison(month.value, priorMonth.value),
      sinceLastWorkout: sessions.isEmpty
          ? null
          : reference.difference(sessions.last.finishedAt!),
    );
  }
}

final class _Period {
  _Period(bool complete) {
    if (!complete) limits.add(AdherenceLimit.incompleteHistory);
  }
  final limits = <AdherenceLimit>{};
  int planned = 0,
      completed = 0,
      partial = 0,
      missed = 0,
      unresolved = 0,
      expected = 0,
      done = 0,
      streak = 0,
      longest = 0;
  void add(int target, int actual, AdherenceLimit? issue) {
    planned++;
    if (issue != null) {
      limits.add(issue);
      unresolved++;
      streak = 0;
      return;
    }
    expected += target;
    done += actual;
    if (actual == target) {
      completed++;
      streak++;
      if (streak > longest) longest = streak;
    } else {
      streak = 0;
      if (actual > 0) {
        partial++;
      } else {
        missed++;
      }
    }
  }

  AdherencePeriod get value => (
    planned: planned,
    completed: completed,
    missed: missed,
    partial: partial,
    unresolved: unresolved,
    plannedSets: unresolved == 0 ? expected : null,
    completedSets: unresolved == 0 ? done : null,
    longestStreak: longest,
    attendancePercent: limits.isEmpty && planned > 0
        ? completed / planned * 100
        : null,
    setPercent: limits.isEmpty && expected > 0 ? done / expected * 100 : null,
    limits: Set<AdherenceLimit>.unmodifiable(limits),
  );
}
