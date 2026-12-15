import '../../athlete_intelligence/service/athlete_adherence_analyzer.dart';
import '../../athlete_intelligence/service/athlete_training_load_analyzer.dart';
import '../../workout/model/workout_session.dart';
import '../model/gym_battle.dart';

/// Private scoring facts only. Never retain weights, sets or workout snapshots.
class BattleLedger {
  BattleLedger(this.plan, this.target, this.since);
  final BattlePlan plan;
  final int target;
  final DateTime since;
  final _ids = <String, DateTime>{};
  final _days = <DateTime, Set<BingoTask>>{};
  final _rest = <DateTime>{};
  BattleProgress? _cached;

  static DateTime _day(DateTime time) {
    final d = time.toLocal();
    return DateTime.utc(d.year, d.month, d.day);
  }

  bool ingest(Iterable<WorkoutSession> history, DateTime now) {
    var changed = false;
    final valid = const AthleteTrainingLoadAnalyzer().completed(history, now);
    for (final s in valid) {
      final start = s.startedAt;
      final finish = s.finishedAt!;
      if (start == null || start.isBefore(since) || !finish.isAfter(start) ||
          !finish.isBefore(plan.end) || _ids.containsKey(s.id) ||
          s.completedSetCount == 0) {
        continue;
      }
      final day = _day(finish);
      final planned = !s.isFreeWorkout && s.programName?.trim().isNotEmpty == true;
      bool validSet(int reps, int seconds, double distance) =>
          reps > 0 || seconds > 0 || (distance.isFinite && distance > 0);
      final done = <String, int>{};
      for (final exercise in s.exercises) {
        final count = exercise.sets.where((set) => set.isCompleted &&
            set.weight.isFinite && set.weight >= 0 &&
            validSet(set.repetitions, set.durationSeconds, set.distanceKm)).length;
        if (count > 0) done[exercise.exercise.id] = count;
      }
      if (done.isEmpty) continue;
      _ids[s.id] = day;
      _rest.remove(day);
      final tasks = _days.putIfAbsent(day, () => {});
      final before = tasks.length;
      tasks.add(BingoTask.logged);
      if (planned) {
        tasks.add(BingoTask.planned);
        if (s.exercises.every((e) => e.recommendedSetCount > 0 &&
            (done[e.exercise.id] ?? 0) >= e.recommendedSetCount)) {
          tasks.add(BingoTask.programGoal);
        }
        if (s.personalRecords.any((r) => done.containsKey(r.exerciseId) &&
            r.improvement > 0 && r.currentWeight.isFinite &&
            !r.recordDate.isBefore(start) && !r.recordDate.isAfter(finish))) {
          tasks.add(BingoTask.personalRecord);
        }
      }
      changed = changed || tasks.length != before;
    }
    if (changed) _cached = null;
    return changed;
  }

  /// A missing workout alone is never proof of rest. Only a trusted archive
  /// with a full day of coverage can attest to this task.
  bool confirmRest(AthletePlanEntry entry, {required String gymId,
      required String memberId, required DateTime now}) {
    final d = entry.date.toLocal();
    final start = DateTime(d.year, d.month, d.day);
    final end = DateTime(d.year, d.month, d.day + 1);
    if (!entry.restDay || !entry.historical || entry.sessionId != null ||
        entry.occurrenceId.trim().isEmpty || entry.programId == null ||
        entry.targets.isNotEmpty ||
        entry.gymId != gymId || entry.memberId != memberId ||
        start.isBefore(since) ||
        end.isAfter(now) || end.isAfter(plan.end) || _days.containsKey(_day(d)) ||
        !_rest.add(_day(d))) {
      return false;
    }
    _cached = null;
    return true;
  }

  bool confirmTogether(String workoutId) {
    final day = _ids[workoutId];
    if (day == null || !_days[day]!.add(BingoTask.together)) return false;
    _cached = null;
    return true;
  }

  BattleProgress get progress => _cached ??= _score();

  BattleProgress _score() {
    final weeks = <int, int>{};
    final candidates = <Set<BingoTask>>[];
    final days = _days.keys.toList()..sort();
    for (final day in days) {
      final tasks = _days[day]!;
      if (plan.kind == BattleKind.program &&
          !tasks.contains(BingoTask.programGoal)) {
        continue;
      }
      if (plan.kind == BattleKind.record &&
          !tasks.contains(BingoTask.personalRecord)) {
        continue;
      }
      final week = day.difference(_day(plan.start)).inDays ~/ 7;
      final count = weeks[week] ?? 0;
      if (count >= 6) continue;
      weeks[week] = count + 1;
      candidates.add(tasks);
    }
    final board = plan.board;
    if (board != null) {
      if (_rest.isNotEmpty) candidates.add({BingoTask.rest});
      final bingo = _match(board, candidates);
      final fraction = bingo.achieved ? 1.0 :
          bingo.marked.length / board.cells.length;
      return (earned: bingo.achieved ? 1 : 0, target: 1,
          fraction: fraction, bingo: bingo);
    }
    final count = plan.kind == BattleKind.monthly ? weeks.length : candidates.length;
    final earned = count.clamp(0, target);
    return (earned: earned, target: target, fraction: earned / target, bingo: null);
  }

  // One cell per day. Try each possible line first to avoid an arbitrary
  // assignment hiding a valid win. Each board has at most six distinct tasks.
  BingoProgress _match(BingoBoard board, List<Set<BingoTask>> days) {
    final cells = board.cells;
    final rows = cells.length ~/ board.columns;
    final orders = [
      for (var r = 0; r < rows; r++)
        cells.skip(r * board.columns).take(board.columns),
      for (var c = 0; c < board.columns; c++)
        List.generate(rows, (r) => cells[r * board.columns + c]),
    ];
    var best = board.evaluate({});
    for (final order in orders) {
      final assigned = <int, BingoTask>{};
      bool assign(BingoTask task, Set<int> seen) {
        for (var i = 0; i < days.length; i++) {
          if (!days[i].contains(task) || !seen.add(i)) continue;
          final previous = assigned[i];
          if (previous == null || assign(previous, seen)) {
            assigned[i] = task;
            return true;
          }
        }
        return false;
      }
      for (final task in {...order, ...cells}) {
        assign(task, {});
      }
      final result = board.evaluate(assigned.values.toSet());
      if (result.achieved) return result;
      if (result.marked.length > best.marked.length) best = result;
    }
    return best;
  }
}
