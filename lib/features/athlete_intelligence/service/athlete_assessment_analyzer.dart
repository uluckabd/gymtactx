import '../../exercise_catalog/model/exercise.dart';
import '../../workout/model/workout_session.dart';
import '../model/athlete_assessment.dart';
import '../model/athlete_muscle_analysis.dart';
import '../model/athlete_plateau_analysis.dart';
import '../model/athlete_set_sample.dart';
import '../model/athlete_strength_point.dart';
import '../model/athlete_strength_progress.dart';
import '../model/athlete_wellness.dart';
import 'athlete_adherence_analyzer.dart';
import 'athlete_fatigue_analyzer.dart';
import 'athlete_muscle_analyzer.dart';
import 'athlete_plateau_analyzer.dart';
import 'athlete_recovery_analyzer.dart';
import 'athlete_training_load_analyzer.dart';

typedef AssessmentInput = ({
  String memberId,
  String? gymId,
  DateTime reference,
  WellnessPolicy policy,
  List<WorkoutSession> sessions,
  List<AthleteSetSample> samples,
  Map<String, Exercise> catalog,
  List<AthleteWellness> reports,
  List<AthletePlanEntry> schedule,
  bool historyComplete,
});

abstract interface class AssessmentAnalyzer {
  AthleteAssessment analyze(AssessmentInput input);
}

final class AthleteAssessmentAnalyzer implements AssessmentAnalyzer {
  const AthleteAssessmentAnalyzer(this.detector);
  final PlateauDetector detector;

  @override
  AthleteAssessment analyze(AssessmentInput input) {
    final reference = input.reference;
    final reports = input.reports
        .where(
          (r) =>
              r.memberId == input.memberId && !r.recordedAt.isAfter(reference),
        )
        .toList();
    final training = const AthleteTrainingLoadAnalyzer().analyze(
      sessions: input.sessions,
      samples: input.samples,
      reports: reports,
      reference: reference,
    );
    final end = reference.add(const Duration(microseconds: 1));
    final muscles = const AthleteMuscleAnalyzer().analyze(
      samples: input.samples,
      exercises: input.catalog.values,
      period: AthleteMusclePeriod.custom(
        end.subtract(input.policy.lookback),
        end,
      ),
    );
    final grouped = <String, List<AthleteSetSample>>{};
    for (final s in input.samples) {
      final exercise = input.catalog[s.exerciseId];
      if (exercise != null && AthletePlateauAnalyzer.supports(exercise)) {
        (grouped[s.exerciseId] ??= []).add(s);
      }
    }
    final plateaus = AthletePlateauSummary(
      grouped.map(
        (id, sets) => MapEntry(
          id,
          detector.analyze(exercise: input.catalog[id]!, samples: sets),
        ),
      ),
    );
    // Reuse the selected best sets instead of estimating each set again.
    final strength = plateaus.byExercise.map(
      (id, result) => MapEntry(
        id,
        AthleteStrengthProgress(
          exerciseId: id,
          points: result.observations.map(
            (p) => AthleteStrengthPoint(
              exerciseId: id,
              sessionId: p.sessionId,
              recordedAt: p.date,
              estimatedOneRepMaxKg: p.estimateKg,
            ),
          ),
        ),
      ),
    );
    final fatigue = const AthleteFatigueAnalyzer().analyze(
      policy: input.policy,
      reference: reference,
      reports: reports,
      training: training,
      strength: strength,
    );
    final findings = <ConcurrentChange>[];
    if (fatigue.trend == FatigueTrend.increasing) {
      final evidence = fatigue.trendEvidence;
      for (final entry in fatigue.decliningExercises.entries) {
        final points = strength[entry.key]!.points;
        final start = points[points.length - AthleteTrendPolicy.minimumSessions]
            .recordedAt;
        final finish = points.last.recordedAt;
        if (start.isBefore(evidence.last.recordedAt) &&
            finish.isAfter(evidence.first.recordedAt)) {
          findings.add((
            exerciseId: entry.key,
            strengthStart: start,
            strengthEnd: finish,
            strengthChangePercent: entry.value,
            fatigueEvidence: evidence,
          ));
        }
      }
    }
    return AthleteAssessment(
      memberId: input.memberId,
      reference: reference,
      policy: input.policy,
      training: training,
      muscles: muscles,
      plateaus: plateaus,
      strength: strength,
      fatigue: fatigue,
      recovery: const AthleteRecoveryAnalyzer().analyze(
        sessions: input.sessions,
        samples: input.samples,
        catalog: input.catalog,
        muscles: muscles,
        reference: reference,
        reports: fatigue.reports,
        latest: fatigue.latest,
      ),
      adherence: const AthleteAdherenceAnalyzer().analyze(
        memberId: input.memberId,
        gymId: input.gymId,
        reference: reference,
        sessions: input.sessions,
        schedule: input.schedule,
        historyComplete: input.historyComplete,
      ),
      findings: findings,
    );
  }
}
