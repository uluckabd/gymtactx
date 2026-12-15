import '../../achievements/model/achievement.dart';

enum BattleKind { weekly, monthly, program, record, bingo, team }
enum BattleStatus { inviting, active, completed, cancelled }
enum BattleMember { invited, joined, declined, left }
enum BattleVisibility { private, participants }
enum BattleAction { accept, decline, leave, start, cancel }
enum BingoTask { planned, rest, logged, together, programGoal, personalRecord }
enum BingoGoal { line, full }

class BingoBoard {
  BingoBoard({required this.columns, required Iterable<BingoTask> tasks,
      this.goal = BingoGoal.line}) : cells = List.unmodifiable(tasks) {
    if (columns < 2 || cells.length < columns * 2 ||
        cells.length % columns != 0 || cells.toSet().length != cells.length) {
      throw ArgumentError('Invalid bingo board');
    }
  }

  final int columns;
  final List<BingoTask> cells;
  final BingoGoal goal;

  BingoProgress evaluate(Set<BingoTask> verified) {
    final marked = cells.toSet().intersection(verified);
    final rows = cells.length ~/ columns;
    final lines = <int>[];
    for (var row = 0; row < rows; row++) {
      if (cells.skip(row * columns).take(columns).every(marked.contains)) {
        lines.add(row);
      }
    }
    final vertical = <int>[];
    for (var col = 0; col < columns; col++) {
      if (List.generate(rows, (r) => cells[r * columns + col])
          .every(marked.contains)) {
        vertical.add(col);
      }
    }
    final full = marked.length == cells.length;
    return (
      marked: Set<BingoTask>.unmodifiable(marked),
      rows: List<int>.unmodifiable(lines),
      columns: List<int>.unmodifiable(vertical),
      full: full,
      achieved: full || (goal == BingoGoal.line &&
          (lines.isNotEmpty || vertical.isNotEmpty)),
    );
  }
}

typedef BingoProgress = ({
  Set<BingoTask> marked, List<int> rows, List<int> columns,
  bool full, bool achieved,
});

/// Frozen at creation. Monthly targets count distinct seven-day periods.
class BattlePlan {
  const BattlePlan({
    required this.title, required this.kind, required this.start,
    required this.end, required this.capacity, required this.target,
    this.description = '', this.board, this.teamGoal = 1,
    this.visibility = BattleVisibility.private,
  });
  final String title, description;
  final BattleKind kind;
  final DateTime start, end;
  final int capacity, target;
  final BattleVisibility visibility;
  final BingoBoard? board;
  final double teamGoal;

  void validate() {
    final duration = end.difference(start);
    if (title.trim().isEmpty || capacity < 2 || !end.isAfter(start) ||
        !end.isAfter(DateTime.now()) || start.isUtc || end.isUtc ||
        target < 1 || !teamGoal.isFinite || teamGoal <= 0 || teamGoal > 1 ||
        (kind == BattleKind.bingo) != (board != null) ||
        (kind == BattleKind.weekly && duration > const Duration(hours: 169)) ||
        (kind == BattleKind.monthly && duration > const Duration(hours: 745))) {
      throw ArgumentError('Invalid battle rules');
    }
    validateTarget(target);
  }

  void validateTarget(int value) {
    final max = switch (kind) {
      BattleKind.weekly => 6,
      BattleKind.monthly => 4,
      BattleKind.record || BattleKind.bingo => 1,
      _ => 6 * ((end.difference(start).inMicroseconds - 1) ~/
          const Duration(days: 7).inMicroseconds + 1),
    };
    if (value < 1 || value > max) throw ArgumentError('Invalid personal goal');
  }
}

typedef BattleProgress = ({
  int earned, int target, double fraction, BingoProgress? bingo,
});

typedef BattleTeam = ({
  String id, Set<String> members, int size, double goal, double progress,
});

/// Only the viewer's own task evidence and explicitly shared normalized
/// contributions belong in this projection.
typedef GymBattle = ({
  String id, String gymId, String owner, BattlePlan plan,
  BattleStatus status, Map<String, BattleMember> participants,
  BattleProgress? mine, Map<String, double> contributions,
  BattleTeam? team, DateTime? activatedAt, DateTime? completedAt,
});

typedef BattleOverview = ({
  List<GymBattle> battles, List<Achievement> achievements,
});
