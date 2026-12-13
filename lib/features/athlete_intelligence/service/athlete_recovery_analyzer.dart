import '../../exercise_catalog/model/exercise.dart';
import '../../workout/model/workout_session.dart';
import '../model/athlete_set_sample.dart';
import '../model/athlete_muscle_analysis.dart';
import '../model/athlete_wellness.dart';

typedef RecoveryInterval = ({
  DateTime? last,
  Duration? sinceLast,
  Duration? averageGap,
  double recentVolumeKg,
});
typedef RecoveryReport = ({
  RecoveryInterval overall,
  Map<MuscleGroup, RecoveryInterval> groups,
  WellnessEvidence latest,
  List<AthleteWellness> reports,
});

final class AthleteRecoveryAnalyzer {
  const AthleteRecoveryAnalyzer();
  RecoveryReport analyze({
    required List<WorkoutSession> sessions,
    required Iterable<AthleteSetSample> samples,
    required Map<String, Exercise> catalog,
    required AthleteMuscleAnalysis muscles,
    required DateTime reference,
    required WellnessEvidence latest,
    required List<AthleteWellness> reports,
  }) {
    final ids = <MuscleGroup, Set<String>>{};
    for (final sample in samples) {
      final exercise = catalog[sample.exerciseId];
      final group = exercise?.muscleGroup;
      if (group == null ||
          exercise!.category == ExerciseCategory.cardio ||
          (exercise.duration ?? 0) > 0) {
        continue;
      }
      (ids[group] ??= <String>{}).add(sample.sessionId);
    }
    final byId = {
      for (final session in sessions) session.id: session.finishedAt!.toUtc(),
    };
    RecoveryInterval interval(Iterable<String> keys, double volume) {
      DateTime? first, last;
      var count = 0;
      for (final id in keys) {
        final date = byId[id];
        if (date == null) continue;
        if (first == null || date.isBefore(first)) first = date;
        if (last == null || date.isAfter(last)) last = date;
        count++;
      }
      return (
        last: last,
        sinceLast: last == null ? null : reference.difference(last),
        averageGap: count < 2 ? null : last!.difference(first!) ~/ (count - 1),
        recentVolumeKg: volume,
      );
    }

    return (
      overall: interval(byId.keys, muscles.total.current.volumeKg),
      latest: latest,
      groups: Map<MuscleGroup, RecoveryInterval>.unmodifiable({
        for (final group in MuscleGroup.values)
          group: interval(
            ids[group] ?? const <String>{},
            muscles.groups[group]!.current.volumeKg,
          ),
      }),
      reports: List<AthleteWellness>.unmodifiable(reports),
    );
  }
}
