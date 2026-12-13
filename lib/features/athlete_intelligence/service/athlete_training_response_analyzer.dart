import 'dart:math';
import '../model/athlete_strength_forecast.dart';
import '../model/athlete_wellness.dart';
import '../model/athlete_set_sample.dart';
import '../model/athlete_plateau_analysis.dart';

enum ResponseFactor {
  weeklyFrequency,
  volumeKg,
  attendancePercent,
  longestBreakDays,
  reportedFatigue,
}

typedef ResponseWindow = ({
  DateTime start,
  DateTime end,
  double changePercent,
  Map<ResponseFactor, double> conditions,
});
typedef PersonalAssociation = ({
  int windows,
  double correlation,
  double minimum,
  double maximum,
});

final class TrainingResponse {
  TrainingResponse(
    List<ResponseWindow> windows,
    Map<ResponseFactor, PersonalAssociation> associations,
  ) : windows = List.unmodifiable(windows),
      associations = Map.unmodifiable(associations);
  final List<ResponseWindow> windows;
  final Map<ResponseFactor, PersonalAssociation> associations;
}

final class AthleteTrainingResponseAnalyzer {
  const AthleteTrainingResponseAnalyzer();

  /// Non-overlapping equal windows ending at the reference instant.
  TrainingResponse analyze({
    required ForecastInput input,
    required Iterable<AthleteSetSample> samples,
    Iterable<AthleteWellness> reports = const [],
    Map<int, double> adherenceByWindow = const {},
  }) {
    final days = input.policy.responseDays;
    final duration = Duration(days: days);
    int index(DateTime date) =>
        input.reference.difference(date).inMicroseconds ~/
        duration.inMicroseconds;
    final buckets = <int, _Window>{};
    for (final p in input.history.observations) {
      if (p.date.isAfter(input.reference)) continue;
      (buckets[index(p.date)] ??= _Window()).points.add(p);
    }
    for (final s in samples) {
      if (s.exerciseId != input.history.exerciseId ||
          !s.isValid ||
          s.performedAt.isAfter(input.reference)) {
        continue;
      }
      final bucket = buckets[index(s.performedAt)];
      if (bucket == null) continue;
      bucket.sessions.add(s.sessionId);
      bucket.volume += s.volumeKg;
    }
    for (final r in reports) {
      if (r.fatigue == null || r.recordedAt.isAfter(input.reference)) continue;
      final bucket = buckets[index(r.recordedAt)];
      if (bucket == null) continue;
      bucket.fatigue[r.recordedAt] = r.fatigue!;
    }
    final windows = <ResponseWindow>[];
    for (final entry in buckets.entries) {
      final bucket = entry.value;
      final points = bucket.points;
      final end = input.reference.subtract(duration * entry.key);
      final start = end.subtract(duration);
      if (points.length < 2 ||
          start.isBefore(input.history.start!) ||
          !points.last.date.isAfter(points.first.date)) {
        continue;
      }
      final change =
          (points.last.estimateKg / points.first.estimateKg - 1) * 100;
      if (!change.isFinite) continue;
      var gap = 0.0;
      for (var i = 1; i < points.length; i++) {
        gap = max(
          gap,
          points[i].date.difference(points[i - 1].date).inMicroseconds /
              Duration.microsecondsPerDay,
        );
      }
      final attendance = adherenceByWindow[entry.key];
      final fatigue = bucket.fatigue.values;
      final conditions = <ResponseFactor, double>{
        ResponseFactor.weeklyFrequency: bucket.sessions.length * 7 / days,
        if (bucket.volume.isFinite) ResponseFactor.volumeKg: bucket.volume,
        ResponseFactor.longestBreakDays: gap,
        if (attendance != null && attendance >= 0 && attendance <= 100)
          ResponseFactor.attendancePercent: attendance,
        if (fatigue.isNotEmpty)
          ResponseFactor.reportedFatigue:
              fatigue.reduce((a, b) => a + b) / fatigue.length,
      };
      windows.add((
        start: start,
        end: end,
        changePercent: change,
        conditions: Map<ResponseFactor, double>.unmodifiable(conditions),
      ));
    }
    final associations = <ResponseFactor, PersonalAssociation>{};
    for (final factor in ResponseFactor.values) {
      var n = 0;
      double mx = 0,
          my = 0,
          xx = 0,
          yy = 0,
          xy = 0,
          low = double.infinity,
          high = double.negativeInfinity;
      for (final window in windows) {
        final x = window.conditions[factor];
        if (x == null) continue;
        final y = window.changePercent;
        low = min(low, x);
        high = max(high, x);
        n++;
        final dx = x - mx, dy = y - my;
        mx += dx / n;
        my += dy / n;
        xx += dx * (x - mx);
        yy += dy * (y - my);
        xy += dx * (y - my);
      }
      if (n < input.policy.minWindows || xx <= 0 || yy <= 0) continue;
      final r = xy / sqrt(xx) / sqrt(yy);
      if (r.isFinite) {
        associations[factor] = (
          windows: n,
          correlation: r.clamp(-1.0, 1.0),
          minimum: low,
          maximum: high,
        );
      }
    }
    return TrainingResponse(windows, associations);
  }
}

final class _Window {
  final points = <PlateauObservation>[];
  final sessions = <String>{};
  double volume = 0;
  final fatigue = <DateTime, double>{};
}
