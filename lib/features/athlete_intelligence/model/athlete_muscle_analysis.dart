import '../../exercise_catalog/model/exercise.dart';

/// UTC instants. Start is inclusive, end is exclusive.
final class AthleteMusclePeriod {
  AthleteMusclePeriod._(this.start, this.end);

  factory AthleteMusclePeriod.custom(DateTime start, DateTime end) {
    if (!start.isBefore(end)) {
      throw ArgumentError('Expected start before end.');
    }
    return AthleteMusclePeriod._(start.toUtc(), end.toUtc());
  }

  factory AthleteMusclePeriod.allTime(DateTime reference) =>
      AthleteMusclePeriod._(null, reference.toUtc());

  factory AthleteMusclePeriod.recent(MuscleWindow window, DateTime reference) {
    final end = reference.toUtc();
    return AthleteMusclePeriod._(
      end.subtract(Duration(days: window.days)),
      end,
    );
  }

  final DateTime? start;
  final DateTime end;

  AthleteMusclePeriod? get previous {
    final boundary = start;
    if (boundary == null) return null;
    return AthleteMusclePeriod._(
      boundary.subtract(end.difference(boundary)),
      boundary,
    );
  }

  bool contains(DateTime instant) =>
      instant.isBefore(end) && (start == null || !instant.isBefore(start!));
}

enum MuscleWindow {
  last7Days(7),
  last30Days(30),
  last90Days(90);

  const MuscleWindow(this.days);
  final int days;
}

typedef MuscleTotals = ({
  int sets,
  int repetitions,
  double volumeKg,
  int sessionCount,
  int exerciseCount,
  DateTime? lastWorkedAt,
  double? setSharePercent,
});

typedef MuscleChange<T extends num> = ({T delta, double? percent});

final class MuscleComparison {
  const MuscleComparison(this.current, this.previous);

  final MuscleTotals current;
  final MuscleTotals? previous;

  static MuscleChange<T> _change<T extends num>(T delta, T baseline) {
    final percent = baseline > 0 ? delta / baseline * 100 : null;
    return (
      delta: delta,
      percent: percent != null && percent.isFinite ? percent : null,
    );
  }

  MuscleChange<int>? get sets => previous == null
      ? null
      : _change(current.sets - previous!.sets, previous!.sets);
  MuscleChange<int>? get repetitions => previous == null
      ? null
      : _change(
          current.repetitions - previous!.repetitions,
          previous!.repetitions,
        );
  MuscleChange<double>? get volumeKg => previous == null
      ? null
      : _change(current.volumeKg - previous!.volumeKg, previous!.volumeKg);
  MuscleChange<int>? get frequency => previous == null
      ? null
      : _change(
          current.sessionCount - previous!.sessionCount,
          previous!.sessionCount,
        );

  double? get shareChangePoints {
    final before = previous?.setSharePercent;
    final now = current.setSharePercent;
    return before == null || now == null ? null : now - before;
  }
}

final class AthleteMuscleAnalysis {
  AthleteMuscleAnalysis({
    required this.period,
    required this.total,
    required this.unassigned,
    required Map<MuscleGroup, MuscleComparison> groups,
    required Map<String, int> unassignedSetsByExercise,
    required Map<String, int> previousUnassignedSetsByExercise,
  }) : groups = Map.unmodifiable(groups),
       unassignedSetsByExercise = Map.unmodifiable(unassignedSetsByExercise),
       previousUnassignedSetsByExercise = Map.unmodifiable(
         previousUnassignedSetsByExercise,
       );

  final AthleteMusclePeriod period;
  final MuscleComparison total;
  final MuscleComparison unassigned;
  final Map<MuscleGroup, MuscleComparison> groups;
  final Map<String, int> unassignedSetsByExercise;
  final Map<String, int> previousUnassignedSetsByExercise;

  List<MuscleGroup> _withSets(int count) => List.unmodifiable(
    groups.keys.where((group) => groups[group]!.current.sets == count),
  );

  List<MuscleGroup> get untrained => _withSets(0);

  List<MuscleGroup> _extreme({required bool highest}) {
    int? target;
    for (final group in groups.values) {
      final count = group.current.sets;
      if (count > 0 &&
          (target == null || (highest ? count > target : count < target))) {
        target = count;
      }
    }
    return target == null ? const [] : _withSets(target);
  }

  List<MuscleGroup> get mostTrained => _extreme(highest: true);
  List<MuscleGroup> get leastTrained => _extreme(highest: false);
}
