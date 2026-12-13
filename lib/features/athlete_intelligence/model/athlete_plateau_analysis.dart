import 'athlete_muscle_analysis.dart';
import 'athlete_strength_progress.dart';

enum PlateauStatus {
  improving,
  stable,
  possiblePlateau,
  declining,
  insufficientData,
}

enum PlateauDataLevel { insufficient, limited, sufficient }

enum PlateauMethod { rules }

enum PlateauReason {
  tooFewSessions,
  shortSpan,
  strengthGain,
  moreRepsAtSameLoad,
  repeatedPerformance,
  sustainedDecline,
  isolatedDrop,
  noRecentGain,
  lowerFrequency,
  lowerVolume,
  changedRoutine,
  longGap,
  slowerProgress,
  mixedPerformance,
  invalidChange,
}

/// Adjustable observation rules, not physiological limits.
final class PlateauPolicy {
  PlateauPolicy({
    this.minimumSessions = 5,
    this.minimumSpan = const Duration(days: 21),
    this.thresholdPercent = AthleteTrendPolicy.thresholdPercentage,
    this.longGap = const Duration(days: 14),
  }) {
    if (minimumSessions < 5 ||
        minimumSpan <= Duration.zero ||
        !thresholdPercent.isFinite ||
        thresholdPercent <= AthleteTrendPolicy.roundingTolerance ||
        longGap <= Duration.zero) {
      throw ArgumentError('Invalid plateau policy');
    }
  }
  final int minimumSessions;
  final Duration minimumSpan;
  final double thresholdPercent;
  final Duration longGap;
}

typedef PlateauObservation = ({
  String sessionId,
  DateTime date,
  double estimateKg,
  double loadKg,
  int reps,
});

final class AthletePlateauAnalysis {
  AthletePlateauAnalysis({
    required this.exerciseId,
    required this.status,
    required this.level,
    required this.policy,
    required this.method,
    required this.version,
    required List<PlateauObservation> observations,
    required Set<PlateauReason> reasons,
    required this.trend,
    required this.changeKg,
    required this.changePercent,
    required this.lastGainIndex,
    required this.longestGap,
    required this.workload,
    required this.workloadPeriod,
    required this.priorChangePercent,
  }) : observations = List.unmodifiable(observations),
       reasons = Set.unmodifiable(reasons);

  final String exerciseId;
  final PlateauStatus status;
  final PlateauDataLevel level;
  final PlateauMethod method;
  final String version;
  final PlateauPolicy policy;
  final List<PlateauObservation> observations;
  final Set<PlateauReason> reasons;
  final AthletePerformanceTrend trend;
  final double? changeKg;
  final double? changePercent;
  final double? priorChangePercent;
  final int? lastGainIndex;
  final Duration? longestGap;
  final MuscleComparison? workload;
  final AthleteMusclePeriod? workloadPeriod;

  int get sessionCount => observations.length;
  DateTime? get start => observations.firstOrNull?.date;
  DateTime? get end => observations.lastOrNull?.date;
  double? get currentStrengthKg => observations.lastOrNull?.estimateKg;
  DateTime? get lastMeaningfulGain =>
      lastGainIndex == null ? null : observations[lastGainIndex!].date;
  int get sessionsWithoutGain =>
      sessionCount == 0 ? 0 : sessionCount - 1 - (lastGainIndex ?? 0);
  Duration? get timeWithoutGain =>
      sessionCount < 2 ? null : end!.difference(lastMeaningfulGain ?? start!);
  Duration? get possiblePlateauDuration =>
      status == PlateauStatus.possiblePlateau ? timeWithoutGain : null;
}

final class AthletePlateauSummary {
  AthletePlateauSummary(Map<String, AthletePlateauAnalysis> results)
    : byExercise = Map.unmodifiable(results);
  final Map<String, AthletePlateauAnalysis> byExercise;
  List<AthletePlateauAnalysis> withStatus(PlateauStatus status) =>
      List.unmodifiable(
        byExercise.values.where((item) => item.status == status),
      );
  late final List<AthletePlateauAnalysis> reviewFirst = List.unmodifiable([
    ...withStatus(PlateauStatus.declining),
    ...withStatus(PlateauStatus.possiblePlateau),
  ]);
}
