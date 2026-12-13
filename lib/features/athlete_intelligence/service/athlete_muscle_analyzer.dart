import '../../exercise_catalog/model/exercise.dart';
import '../model/athlete_muscle_analysis.dart';
import '../model/athlete_set_sample.dart';

final class AthleteMuscleAnalyzer {
  const AthleteMuscleAnalyzer();

  // The history adapter deduplicates sessions before flattening them.
  // Identical sets within one workout are still separate observations.
  AthleteMuscleAnalysis analyze({
    required Iterable<AthleteSetSample> samples,
    required Iterable<Exercise> exercises,
    required AthleteMusclePeriod period,
  }) {
    final catalog = {for (final exercise in exercises) exercise.id: exercise};
    final previousPeriod = period.previous;
    final current = _Distribution();
    final previous = _Distribution();
    for (final sample in samples) {
      if (!sample.isValid) continue;
      final date = sample.performedAt;
      final bucket = period.contains(date)
          ? current
          : previousPeriod?.contains(date) == true
          ? previous
          : null;
      if (bucket == null) continue;
      final exercise = catalog[sample.exerciseId];
      if (exercise?.category == ExerciseCategory.cardio ||
          (exercise?.duration ?? 0) > 0) {
        continue;
      }
      final volume = sample.volumeKg;
      if (!(bucket.total.volume + volume).isFinite) continue;
      bucket.add(sample, exercise?.muscleGroup, volume);
    }

    MuscleComparison compare(_Totals now, _Totals before) => MuscleComparison(
      now.snapshot(current.total.sets),
      previous.total.sets == 0 ? null : before.snapshot(previous.total.sets),
    );

    return AthleteMuscleAnalysis(
      period: period,
      total: compare(current.total, previous.total),
      groups: {
        for (final group in MuscleGroup.values)
          group: compare(current.groups[group]!, previous.groups[group]!),
      },
      unassigned: compare(current.unknown, previous.unknown),
      unassignedSetsByExercise: current.unassigned,
      previousUnassignedSetsByExercise: previous.unassigned,
    );
  }
}

final class _Distribution {
  final total = _Totals();
  final unknown = _Totals();
  final groups = {for (final group in MuscleGroup.values) group: _Totals()};
  final unassigned = <String, int>{};

  void add(AthleteSetSample sample, MuscleGroup? primary, double volume) {
    total.add(sample, volume);
    if (primary == null) {
      unassigned.update(sample.exerciseId, (n) => n + 1, ifAbsent: () => 1);
      unknown.add(sample, volume);
    } else {
      groups[primary]!.add(sample, volume);
    }
  }
}

final class _Totals {
  int sets = 0;
  int repetitions = 0;
  double volume = 0;
  final sessions = <String>{};
  final exercises = <String>{};
  DateTime? last;

  void add(AthleteSetSample sample, double kg) {
    sets++;
    repetitions += sample.repetitions;
    volume += kg;
    sessions.add(sample.sessionId);
    exercises.add(sample.exerciseId);
    if (last == null || sample.performedAt.isAfter(last!)) {
      last = sample.performedAt;
    }
  }

  MuscleTotals snapshot(int allSets) => (
    sets: sets,
    repetitions: repetitions,
    volumeKg: volume,
    sessionCount: sessions.length,
    exerciseCount: exercises.length,
    lastWorkedAt: last?.toUtc(),
    setSharePercent: allSets == 0 ? null : sets / allSets * 100,
  );
}
