import 'package:gymtactx/features/athlete_intelligence/model/athlete_strength_point.dart';

enum AthletePerformanceTrend { rising, falling, stable, insufficientData }

abstract final class AthleteTrendPolicy {
  // Tek bir uç değerin etkisini sınırlamak için tek sayıda ölçüm kullanılır.
  static const windowSize = 3;
  static const minimumSessions = 2 * windowSize;
  static const thresholdPercentage = 2.0;
  // Ondalıklı ağırlıklarda eşik karşılaştırmasının yuvarlama payı (yüzde puan).
  static const roundingTolerance = 1e-12;
  static const minimumWeeklySpan = Duration(days: 7);
}

final class AthleteStrengthProgress {
  AthleteStrengthProgress({
    required this.exerciseId,
    required Iterable<AthleteStrengthPoint> points,
  }) : points = _sessionPoints(exerciseId, points);

  static List<AthleteStrengthPoint> _sessionPoints(
    String exerciseId,
    Iterable<AthleteStrengthPoint> points,
  ) {
    final best = <String, AthleteStrengthPoint>{};
    for (final point in points) {
      final kg = point.estimatedOneRepMaxKg;
      if (point.exerciseId != exerciseId ||
          exerciseId.trim().isEmpty ||
          point.sessionId.trim().isEmpty ||
          !kg.isFinite ||
          kg <= 0) {
        continue;
      }
      final previous = best[point.sessionId];
      if (previous == null || kg > previous.estimatedOneRepMaxKg) {
        best[point.sessionId] = point;
      }
    }
    final sorted = best.values.toList()
      ..sort((a, b) {
        final order = a.recordedAt.compareTo(b.recordedAt);
        return order != 0 ? order : a.sessionId.compareTo(b.sessionId);
      });
    return List.unmodifiable(sorted);
  }

  final String exerciseId;
  final List<AthleteStrengthPoint> points;

  int get sessionCount => points.length;

  bool get hasData => points.isNotEmpty;

  bool get hasComparison => points.length >= 2;

  double? get initialStrengthKg =>
      hasData ? points.first.estimatedOneRepMaxKg : null;

  double? get currentStrengthKg =>
      hasData ? points.last.estimatedOneRepMaxKg : null;

  double? get bestStrengthKg {
    if (!hasData) return null;

    return points
        .map((point) => point.estimatedOneRepMaxKg)
        .reduce((a, b) => a > b ? a : b);
  }

  double? get changeKg {
    if (!hasComparison) return null;

    return currentStrengthKg! - initialStrengthKg!;
  }

  double? get changePercentage {
    final initial = initialStrengthKg;
    final change = changeKg;

    if (initial == null || initial <= 0 || change == null) {
      return null;
    }

    return _percentage(change, initial);
  }

  static double? _percentage(double change, double baseline) {
    final result = change / baseline * 100;
    return result.isFinite ? result : null;
  }

  double? get weeklyChangeKg {
    if (!hasComparison) return null;
    final span = points.last.recordedAt.difference(points.first.recordedAt);
    if (span < AthleteTrendPolicy.minimumWeeklySpan) return null;
    final weeks = span.inMicroseconds / const Duration(days: 7).inMicroseconds;
    return changeKg! / weeks;
  }

  double _median(int start) {
    final values =
        points
            .skip(start)
            .take(AthleteTrendPolicy.windowSize)
            .map((p) => p.estimatedOneRepMaxKg)
            .toList()
          ..sort();
    return values[values.length ~/ 2];
  }

  // Son iki örtüşmeyen antrenman grubunun medyanlarını karşılaştır.
  late final ({double kg, double? percentage})? _recent = _compareWindows();

  ({double kg, double? percentage})? _compareWindows() {
    if (sessionCount < AthleteTrendPolicy.minimumSessions) return null;
    final baseline = _median(sessionCount - AthleteTrendPolicy.minimumSessions);
    final delta =
        _median(sessionCount - AthleteTrendPolicy.windowSize) - baseline;
    return (kg: delta, percentage: _percentage(delta, baseline));
  }

  double? get recentChangeKg => _recent?.kg;
  double? get recentChangePercentage => _recent?.percentage;

  AthletePerformanceTrend get trend => classifyTrend(recentChangePercentage);

  static AthletePerformanceTrend classifyTrend(
    double? percent, {
    double thresholdPercentage = AthleteTrendPolicy.thresholdPercentage,
  }) {
    if (percent == null ||
        !percent.isFinite ||
        !thresholdPercentage.isFinite ||
        thresholdPercentage <= AthleteTrendPolicy.roundingTolerance) {
      return AthletePerformanceTrend.insufficientData;
    }
    final threshold =
        thresholdPercentage - AthleteTrendPolicy.roundingTolerance;
    if (percent >= threshold) return AthletePerformanceTrend.rising;
    if (percent <= -threshold) return AthletePerformanceTrend.falling;
    return AthletePerformanceTrend.stable;
  }
}
