import 'package:gymtactx/features/athlete_intelligence/data/athlete_history_source.dart';
import 'package:gymtactx/features/athlete_intelligence/data/athlete_local_history_source.dart';
import 'package:gymtactx/features/athlete_intelligence/data/athlete_wellness_source.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_assessment.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_muscle_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_plateau_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_set_sample.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_strength_forecast.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_strength_progress.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_wellness.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_adherence_analyzer.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_assessment_analyzer.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_forecast_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_muscle_analyzer.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_performance_forecaster.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_plateau_analyzer.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_scenario_engine.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_strength_analyzer.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_training_load_analyzer.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';

typedef _History = ({
  List<WorkoutSession> sessions,
  List<AthleteSetSample> samples,
});

final class AthleteAnalysisService {
  AthleteAnalysisService({
    required this.source,
    required this.memberId,
    required this.gymId,
    required this.isCurrent,
    required this.catalog,
    this.analyzer = const AthleteStrengthAnalyzer(),
  });

  factory AthleteAnalysisService.fromSession({
    required AppSession session,
    ExerciseCatalog? catalog,
  }) {
    final source = AthleteLocalHistorySource.fromSession(session: session);
    final generation = session.generation;
    final identity = session.identity;
    return AthleteAnalysisService(
      source: source,
      memberId: source.memberId,
      gymId: source.gymId,
      isCurrent: () =>
          session.isCurrent(generation) && session.identity == identity,
      catalog: catalog ?? ExerciseCatalog.shared,
    );
  }

  final AthleteHistorySource source;
  final String memberId;
  final String? gymId;
  final bool Function() isCurrent;
  final ExerciseCatalog catalog;
  final AthleteStrengthAnalyzer analyzer;
  (int, DateTime, Future<_History>)? _snapshot;

  // Only immutable, revisioned local histories can be reused across requests.
  Future<_History> _load(
    AthleteSessionHistorySource history,
    DateTime reference,
  ) {
    _checkSession();
    final revision = history is AthleteLocalHistorySource
        ? history.revision?.call()
        : null;
    final cached = _snapshot;
    if (revision != null &&
        cached != null &&
        cached.$1 == revision &&
        cached.$2 == reference) {
      return cached.$3;
    }
    Future<_History> prepare() async {
      final rows = await history.loadSessions(memberId: memberId, gymId: gymId);
      _checkSession();
      final sessions = List<WorkoutSession>.unmodifiable(
        const AthleteTrainingLoadAnalyzer().completed(rows, reference),
      );
      return (sessions: sessions, samples: history.samplesFor(sessions));
    }

    final future = prepare();
    if (revision != null) _snapshot = (revision, reference, future);
    return future;
  }

  void invalidateHistory() => _snapshot = null;

  Future<List<WorkoutSession>> sessionsAt(DateTime reference) async {
    final history = source;
    if (history is! AthleteSessionHistorySource) {
      throw UnsupportedError('Session history required');
    }
    final batch = await _load(history, reference.toUtc());
    _checkSession();
    return batch.sessions;
  }

  Future<List<AthleteSetSample>> samplesAt(DateTime reference) async {
    final history = source;
    if (history is! AthleteSessionHistorySource) {
      return _analyze(
        (samples) => List.unmodifiable(
          samples.where((s) => !s.performedAt.isAfter(reference)),
        ),
      );
    }
    final snapshot = await _load(history, reference.toUtc());
    _checkSession();
    return snapshot.samples;
  }

  void _checkSession() {
    if (!isCurrent()) throw StateError('Athlete session is no longer active.');
  }

  Future<T> _analyze<T>(T Function(List<AthleteSetSample>) compute) async {
    _checkSession();
    final samples = await source.loadSamples(memberId: memberId, gymId: gymId);
    _checkSession();
    return compute(samples);
  }

  Future<AthleteAssessment> analyzeAssessment({
    required DateTime reference,
    AthleteWellnessSource? wellness,
    Iterable<AthletePlanEntry> schedule = const [],
    bool historyComplete = false,
    WellnessPolicy? policy,
    PlateauPolicy? plateauPolicy,
  }) async {
    _checkSession();
    final history = source;
    if (history is! AthleteSessionHistorySource) {
      throw UnsupportedError(
        'Session history required for duration and adherence',
      );
    }
    final instant = reference.toUtc();
    final plans = List<AthletePlanEntry>.unmodifiable(schedule);
    final batch = await _load(history, instant);
    _checkSession();
    final reports = wellness == null
        ? const <AthleteWellness>[]
        : await wellness.loadReports(
            memberId: memberId,
            gymId: gymId,
            through: instant,
          );
    _checkSession();
    final engine = AthleteAssessmentAnalyzer(
      AthletePlateauAnalyzer(strength: analyzer, policy: plateauPolicy),
    );
    return engine.analyze((
      memberId: memberId,
      gymId: gymId,
      reference: instant,
      policy: policy ?? WellnessPolicy(),
      sessions: batch.sessions,
      samples: batch.samples,
      catalog: {for (final d in catalog.details) d.id: d.exercise},
      reports: reports,
      schedule: plans,
      historyComplete: historyComplete,
    ));
  }

  Future<AthleteForecastReport> analyzeForecast({
    required String exerciseId,
    required DateTime reference,
    required Duration horizon,
    ForecastPolicy? policy,
    PlateauPolicy? plateauPolicy,
    StrengthForecastEngine engine = const AthletePerformanceForecaster(),
    double? goalKg,
    DateTime? deadline,
    Iterable<AthleteScenario> scenarios = const [],
    AthleteWellnessSource? wellness,
    Iterable<AthletePlanEntry> schedule = const [],
    bool historyComplete = false,
    bool validate = false,
  }) async {
    _checkSession();
    final exercise = catalog.details
        .where((d) => d.id == exerciseId)
        .firstOrNull
        ?.exercise;
    if (exercise == null || !AthletePlateauAnalyzer.supports(exercise)) {
      throw ArgumentError.value(exerciseId, 'exerciseId');
    }
    final instant = reference.toUtc();
    final plans = List<AthletePlanEntry>.unmodifiable(schedule);
    final alternatives = List<AthleteScenario>.unmodifiable(scenarios);
    final history = source;
    List<WorkoutSession> sessions = const [];
    final List<AthleteSetSample> raw;
    if (history is AthleteSessionHistorySource) {
      final batch = await _load(history, instant);
      _checkSession();
      sessions = batch.sessions;
      raw = batch.samples;
    } else {
      raw = await history.loadSamples(memberId: memberId, gymId: gymId);
      _checkSession();
    }
    final samples = raw
        .where(
          (s) =>
              s.exerciseId == exerciseId &&
              s.isValid &&
              s.volumeKg.isFinite &&
              !s.performedAt.isAfter(instant),
        )
        .toList();
    final reports = wellness == null
        ? const <AthleteWellness>[]
        : await wellness.loadReports(
            memberId: memberId,
            gymId: gymId,
            through: instant,
          );
    _checkSession();
    final result =
        await AthleteForecastAnalysis(
          engine,
          AthletePlateauAnalyzer(strength: analyzer, policy: plateauPolicy),
        ).analyze(
          exercise: exercise,
          reference: instant,
          horizon: horizon,
          samples: samples,
          sessions: sessions,
          reports: reports,
          memberId: memberId,
          gymId: gymId,
          schedule: plans,
          historyComplete:
              historyComplete && history is AthleteSessionHistorySource,
          policy: policy ?? ForecastPolicy(),
          scenarios: alternatives,
          validate: validate,
          goalKg: goalKg,
          deadline: deadline,
        );
    _checkSession();
    return result;
  }

  Future<AthletePlateauAnalysis> analyzePlateau({
    required String exerciseId,
    PlateauPolicy? policy,
  }) => _analyze((samples) {
    final exercise = catalog.details
        .where((d) => d.id == exerciseId)
        .firstOrNull
        ?.exercise;
    if (exercise == null) throw ArgumentError.value(exerciseId, 'exerciseId');
    return AthletePlateauAnalyzer(
      policy: policy,
      strength: analyzer,
    ).analyze(exercise: exercise, samples: samples);
  });

  Future<AthletePlateauSummary> analyzeAllPlateaus({PlateauPolicy? policy}) =>
      _analyze((samples) {
        final exercises = {
          for (final detail in catalog.details)
            if (AthletePlateauAnalyzer.supports(detail.exercise))
              detail.id: detail.exercise,
        };
        final groups = <String, List<AthleteSetSample>>{};
        for (final sample in samples) {
          if (exercises.containsKey(sample.exerciseId) && sample.isValid) {
            (groups[sample.exerciseId] ??= []).add(sample);
          }
        }
        final detector = AthletePlateauAnalyzer(
          policy: policy,
          strength: analyzer,
        );
        return AthletePlateauSummary(
          groups.map(
            (id, sets) => MapEntry(
              id,
              detector.analyze(exercise: exercises[id]!, samples: sets),
            ),
          ),
        );
      });

  Future<AthleteMuscleAnalysis> analyzeMuscles({
    required AthleteMusclePeriod period,
  }) => _analyze(
    (samples) => const AthleteMuscleAnalyzer().analyze(
      samples: samples,
      exercises: catalog.details.map((detail) => detail.exercise),
      period: period,
    ),
  );

  AthleteStrengthProgress _progress(
    String id,
    List<AthleteSetSample> samples,
  ) => AthleteStrengthProgress(
    exerciseId: id,
    points: analyzer.analyzeExercise(exerciseId: id, samples: samples),
  );

  Future<AthleteStrengthProgress> analyzeExercise({
    required String exerciseId,
  }) => _analyze((samples) {
    if (!catalog.details.any(
      (detail) =>
          detail.id == exerciseId &&
          AthletePlateauAnalyzer.supports(detail.exercise),
    )) {
      throw ArgumentError.value(exerciseId, 'exerciseId');
    }
    return _progress(exerciseId, samples);
  });

  Future<Map<String, AthleteStrengthProgress>> analyzeAllExercises() =>
      _analyze((samples) {
        final ids = {
          for (final d in catalog.details)
            if (AthletePlateauAnalyzer.supports(d.exercise)) d.id,
        };
        final groups = <String, List<AthleteSetSample>>{};
        for (final sample in samples) {
          if (ids.contains(sample.exerciseId)) {
            (groups[sample.exerciseId] ??= []).add(sample);
          }
        }
        final results = groups.map(
          (id, group) => MapEntry(id, _progress(id, group)),
        );
        results.removeWhere((_, progress) => !progress.hasData);
        return Map<String, AthleteStrengthProgress>.unmodifiable(results);
      });
}
