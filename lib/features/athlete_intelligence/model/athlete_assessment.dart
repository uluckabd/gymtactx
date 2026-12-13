import '../service/athlete_adherence_analyzer.dart';
import '../service/athlete_fatigue_analyzer.dart';
import '../service/athlete_recovery_analyzer.dart';
import '../service/athlete_training_load_analyzer.dart';
import 'athlete_muscle_analysis.dart';
import 'athlete_plateau_analysis.dart';
import 'athlete_strength_progress.dart';
import 'athlete_wellness.dart';

enum AssessmentMethod { rules }

typedef ConcurrentChange = ({
  String exerciseId,
  DateTime strengthStart,
  DateTime strengthEnd,
  double strengthChangePercent,
  List<AthleteWellness> fatigueEvidence,
});

final class AthleteAssessment {
  AthleteAssessment({
    required this.memberId,
    required this.reference,
    required this.policy,
    required this.training,
    required this.muscles,
    required this.plateaus,
    required Map<String, AthleteStrengthProgress> strength,
    required this.fatigue,
    required this.recovery,
    required this.adherence,
    required List<ConcurrentChange> findings,
  }) : strength = Map.unmodifiable(strength),
       findings = List.unmodifiable(findings);
  final AssessmentMethod method = AssessmentMethod.rules;
  final String version = '1.0.0';
  final String memberId;
  final DateTime reference;
  final WellnessPolicy policy;
  final TrainingLoadReport training;
  final AthleteMuscleAnalysis muscles;
  final AthletePlateauSummary plateaus;
  final Map<String, AthleteStrengthProgress> strength;
  final FatigueReport fatigue;
  final RecoveryReport recovery;
  final AdherenceReport adherence;
  final List<ConcurrentChange> findings;
}
