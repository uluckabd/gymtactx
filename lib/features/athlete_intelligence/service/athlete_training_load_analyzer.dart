import 'package:gymtactx/features/athlete_intelligence/data/athlete_workout_adapter.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_set_sample.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_wellness.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';

typedef TrainingLoad = ({
  int sessions,
  int sets,
  int repetitions,
  double volumeKg,
  Duration? duration,
  int timedSessions,
  double? sessionRpe,
  int ratedSessions,
});

final class LoadComparison {
  const LoadComparison(this.current, this.previous);
  final TrainingLoad current, previous;
  double? get volumeDeltaKg =>
      previous.sessions == 0 ? null : current.volumeKg - previous.volumeKg;
  int? get frequencyDelta =>
      previous.sessions == 0 ? null : current.sessions - previous.sessions;
  double? get rpeDelta =>
      current.ratedSessions == current.sessions &&
          previous.ratedSessions == previous.sessions &&
          current.sessionRpe != null &&
          previous.sessionRpe != null
      ? current.sessionRpe! - previous.sessionRpe!
      : null;
}

typedef TrainingLoadReport = ({
  Map<DateTime, TrainingLoad> daily,
  Map<DateTime, TrainingLoad> weekly,
  TrainingLoad total,
  LoadComparison last7,
  LoadComparison last28,
  int longestStreak,
  int latestStreak,
  List<Duration> restIntervals,
  Map<String, AthleteWellness> rpeEvidence,
});

DateTime utcDay(DateTime instant) {
  final date = instant.toUtc();
  return DateTime.utc(date.year, date.month, date.day);
}

final class AthleteTrainingLoadAnalyzer {
  const AthleteTrainingLoadAnalyzer();

  List<WorkoutSession> completed(
    Iterable<WorkoutSession> history,
    DateTime reference,
  ) {
    final seen = <String>{};
    return history
        .where(
          (s) =>
              s.status == WorkoutSessionStatus.completed &&
              s.finishedAt != null &&
              s.startedAt?.isAfter(s.finishedAt!) != true &&
              !s.finishedAt!.isAfter(reference) &&
              s.id.trim().isNotEmpty &&
              seen.add(s.id),
        )
        .toList()
      ..sort((a, b) => a.finishedAt!.compareTo(b.finishedAt!));
  }

  /// Input sessions are the chronological, unique output of completed().
  TrainingLoadReport analyze({
    required List<WorkoutSession> sessions,
    required Iterable<AthleteSetSample> samples,
    required Iterable<AthleteWellness> reports,
    required DateTime reference,
  }) {
    final ratings = <String, AthleteWellness>{};
    for (final r in reports) {
      if (r.sessionId == null ||
          r.rpe == null ||
          r.recordedAt.isAfter(reference)) {
        continue;
      }
      final old = ratings[r.sessionId];
      if (old == null || !r.recordedAt.isBefore(old.recordedAt)) {
        ratings[r.sessionId!] = r;
      }
    }
    final volumes = <String, double>{};
    for (final s in samples) {
      if (!s.isValid) continue;
      final sum = (volumes[s.sessionId] ?? 0) + s.volumeKg;
      if (sum.isFinite) volumes[s.sessionId] = sum;
    }
    final daily = <DateTime, _Load>{}, weekly = <DateTime, _Load>{};
    final total = _Load(),
        week = _Load(),
        priorWeek = _Load(),
        month = _Load(),
        priorMonth = _Load();
    final rests = <Duration>[];
    final evidence = <String, AthleteWellness>{};
    DateTime? last, lastDay;
    var streak = 0, longest = 0;
    for (final session in sessions) {
      final end = session.finishedAt!.toUtc();
      final day = utcDay(end);
      final monday = day.subtract(Duration(days: day.weekday - 1));
      final start = session.startedAt;
      if (last != null &&
          start != null &&
          !start.isBefore(last) &&
          !start.isAfter(end)) {
        rests.add(start.difference(last));
      }
      last = end;
      if (day != lastDay) {
        streak = lastDay != null && day.difference(lastDay).inDays == 1
            ? streak + 1
            : 1;
        if (streak > longest) longest = streak;
        lastDay = day;
      }
      final age = reference.difference(end);
      final elapsed = session.elapsedDuration;
      final duration = elapsed > Duration.zero ? elapsed : null;
      final report = ratings[session.id];
      final rating = report == null || report.recordedAt.isBefore(end)
          ? null
          : report.rpe;
      final rpe = duration == null || rating == null
          ? null
          : rating * duration.inMicroseconds / Duration.microsecondsPerMinute;
      if (rpe != null) evidence[session.id] = report!;
      var sets = 0, reps = 0;
      for (final exercise in session.exercises) {
        final usesReps = AthleteWorkoutAdapter.usesRepetitions(exercise);
        for (final set in exercise.sets) {
          if (!set.isCompleted ||
              set.durationSeconds < 0 ||
              !set.distanceKm.isFinite ||
              set.distanceKm < 0 ||
              set.repetitions < 0 ||
              ((!usesReps || set.repetitions == 0) &&
                  set.durationSeconds == 0 &&
                  set.distanceKm == 0) ||
              !set.weight.isFinite ||
              set.weight < 0) {
            continue;
          }
          sets++;
          if (set.durationSeconds == 0 && set.distanceKm == 0) {
            reps += set.repetitions;
          }
        }
      }
      for (final bucket in [
        total,
        daily.putIfAbsent(day, _Load.new),
        weekly.putIfAbsent(monday, _Load.new),
        if (age < const Duration(days: 7))
          week
        else if (age < const Duration(days: 14))
          priorWeek,
        if (age < const Duration(days: 28))
          month
        else if (age < const Duration(days: 56))
          priorMonth,
      ]) {
        bucket.add(sets, reps, volumes[session.id] ?? 0, duration, rpe);
      }
    }
    Map<DateTime, TrainingLoad> freeze(Map<DateTime, _Load> map) =>
        Map.unmodifiable(map.map((k, v) => MapEntry(k, v.value)));
    return (
      daily: freeze(daily),
      weekly: freeze(weekly),
      total: total.value,
      last7: LoadComparison(week.value, priorWeek.value),
      last28: LoadComparison(month.value, priorMonth.value),
      longestStreak: longest,
      rpeEvidence: Map<String, AthleteWellness>.unmodifiable(evidence),
      latestStreak: streak,
      restIntervals: List<Duration>.unmodifiable(rests),
    );
  }
}

final class _Load {
  int sessions = 0, sets = 0, reps = 0, timed = 0, rated = 0;
  double volume = 0, rpe = 0;
  Duration duration = Duration.zero;
  void add(
    int count,
    int repetitions,
    double kg,
    Duration? time,
    double? effort,
  ) {
    sessions++;
    sets += count;
    reps += repetitions;
    if ((volume + kg).isFinite) volume += kg;
    if (time != null) {
      duration += time;
      timed++;
    }
    if (effort != null) {
      rpe += effort;
      rated++;
    }
  }

  TrainingLoad get value => (
    sessions: sessions,
    sets: sets,
    repetitions: reps,
    volumeKg: volume,
    duration: timed > 0 ? duration : null,
    timedSessions: timed,
    sessionRpe: rated > 0 ? rpe : null,
    ratedSessions: rated,
  );
}
