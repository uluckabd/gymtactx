import 'package:flutter/foundation.dart';
import 'package:gymtactx/features/athlete_intelligence/data/athlete_local_history_source.dart';
import 'package:gymtactx/features/athlete_intelligence/data/athlete_wellness_source.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_assessment.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_muscle_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_plateau_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_set_sample.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_strength_progress.dart';
import 'package:gymtactx/features/athlete_intelligence/model/athlete_wellness.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_adherence_analyzer.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_analysis_service.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_forecast_analysis.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_muscle_analyzer.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_plateau_analyzer.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_scenario_engine.dart';
import 'package:gymtactx/features/athlete_intelligence/service/athlete_training_load_analyzer.dart';
import 'package:gymtactx/features/auth/data/demo_account.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/calendar/model/scheduled_workout.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/workout/data/workout_history_store.dart';
import 'package:gymtactx/features/workout/model/workout_session.dart';

final class AthleteNotes extends ChangeNotifier
    implements AthleteWellnessSource {
  final _reports = <AthleteWellness>[];
  final _goals = <String, double>{};
  final _goalChanges = ValueNotifier<(String, double?)?>(null);
  void add(AthleteWellness report) {
    _reports.add(report);
    notifyListeners();
  }

  @override
  Future<List<AthleteWellness>> loadReports({
    required String memberId,
    required String? gymId,
    required DateTime through,
  }) async => List.unmodifiable(
    _reports.where(
      (r) => r.memberId == memberId && !r.recordedAt.isAfter(through),
    ),
  );
}

enum AnalysisState { loading, ready, failed, closed }

final class AthleteController extends ChangeNotifier {
  // The session replaces its history on every account transition.
  static final _notes = Expando<AthleteNotes>();
  factory AthleteController.member(
    AppSession session, {
    DateTime Function()? clock,
  }) {
    final store = session.workoutHistory;
    return AthleteController._(
      session,
      store,
      session.identity?.memberId ?? '',
      false,
      _notes[store] ??= AthleteNotes(),
      const [],
      const {},
      () =>
          session.kind != SessionKind.demo ||
          DemoAccount.find(session.identity?.accountId ?? '')?.role !=
              DemoAccountRole.coach,
      clock ?? DateTime.now,
    );
  }
  factory AthleteController.demo({
    required AppSession session,
    required WorkoutHistoryStore store,
    required String memberId,
    required List<AthletePlanEntry> plans,
    required Map<DateTime, ScheduledWorkout> calendar,
    required bool Function() authorized,
    required Map<String, double> goals,
  }) {
    if (session.kind != SessionKind.demo ||
        DemoAccount.find(session.identity?.accountId ?? '')?.role !=
            DemoAccountRole.coach ||
        !authorized() ||
        identical(store, session.workoutHistory)) {
      throw StateError('Invalid demo scope');
    }
    return AthleteController._(
      session,
      store,
      memberId,
      true,
      AthleteNotes().._goals.addAll(goals),
      plans,
      calendar,
      authorized,
      DateTime.now,
    );
  }
  AthleteController._(
    this.session,
    this._store,
    this.memberId,
    this.coach,
    this._local,
    this._plans,
    this._calendar,
    this._authorized,
    this.clock,
  ) : _generation = session.generation {
    final gym = session.identity?.gymId;
    service = AthleteAnalysisService(
      source: AthleteLocalHistorySource.fromStore(
        memberId: memberId,
        gymId: gym,
        store: _store,
        isCurrent: () => active,
      ),
      memberId: memberId,
      gymId: gym,
      isCurrent: () => active,
      catalog: ExerciseCatalog.shared,
    );
    session.addListener(_changed);
    _store.addListener(_changed);
    _local.addListener(_changed);
    _local._goalChanges.addListener(_goalChanged);
    service.catalog.addListener(_changed);
    refresh();
  }
  final AppSession session;
  final WorkoutHistoryStore _store;
  final String memberId;
  final bool coach;
  final AthleteNotes _local;
  final List<AthletePlanEntry> _plans;
  final Map<DateTime, ScheduledWorkout> _calendar;
  final bool Function() _authorized;
  final int _generation;
  final DateTime Function() clock;
  late final AthleteAnalysisService service;
  bool _disposed = false;
  int _revision = 0;
  bool get active =>
      !_disposed &&
      session.isCurrent(_generation) &&
      session.identity != null &&
      _authorized();
  AnalysisState state = AnalysisState.loading;
  AthleteAssessment? _report;
  AthleteAssessment? get report => active ? _report : null;
  List<WorkoutSession>? _sessions;
  DateTime? _reference;
  List<WorkoutSession> get sessions {
    final reference = _reference;
    if (!active || reference == null) return const [];
    // Synchronous readers may arrive before the first report is ready.
    return _sessions ??= List.unmodifiable(
      const AthleteTrainingLoadAnalyzer()
          .completed(_store.sessions, reference)
          .reversed,
    );
  }

  Map<DateTime, ScheduledWorkout> get calendar => active ? _calendar : const {};
  Map<String, Exercise> _exercises = {};
  Map<String, Exercise> get exercises => active ? _exercises : const {};
  String get firstId =>
      report?.strength.keys.firstOrNull ?? exercises.keys.firstOrNull ?? '';
  final _forecast = <(String, int), Future<AthleteForecastReport>>{};
  final _issued = <(String, int), AthleteForecastReport>{};
  final _muscles = <int, Future<MuscleDetail>>{};
  final _strength = <(String, int), AthleteStrengthProgress>{};
  final _charts = <(String, int), List<PlateauObservation>>{};
  void _checkReady() {
    if (!active || _report == null) throw StateError('Analysis unavailable');
  }

  List<PlateauObservation> chart(String id, int days) {
    _checkReady();
    return _charts.putIfAbsent((id, days), () {
      final observations =
          _report!.plateaus.byExercise[id]?.observations ??
          const <PlateauObservation>[];
      if (days == 0) return observations;
      final period = _period(days);
      return List.unmodifiable(
        observations.where((p) => period.contains(p.date)),
      );
    });
  }

  final _scenarios = <String, List<AthleteScenario>>{};
  List<AthleteScenario> scenariosFor(String id) => !active
      ? const []
      : _scenarios[id] ??
            [
              AthleteScenario(id: 'A'),
              AthleteScenario(id: 'B', volumePerSessionFactor: 1.1),
            ];
  void keepScenarios(String id, List<AthleteScenario> items) {
    if (active) _scenarios[id] = List.unmodifiable(items);
  }

  void _changed() {
    refresh();
  }

  void _invalidate() {
    service.invalidateHistory();
    _charts.clear();
    _forecast.clear();
    _issued.clear();
    _muscles.clear();
    _strength.clear();
    if (!active) _scenarios.clear();
    _report = null;
    _sessions = null;
  }

  Future<void> refresh() async {
    if (_disposed) return;
    final token = ++_revision;
    _invalidate();
    _reference = null;
    state = active ? AnalysisState.loading : AnalysisState.closed;
    notifyListeners();
    if (!active) return;
    _exercises = Map.unmodifiable({
      for (final d in service.catalog.details)
        if (AthletePlateauAnalyzer.supports(d.exercise)) d.id: d.exercise,
    });
    try {
      final reference = clock().toUtc();
      _reference = reference;
      final next = await service.analyzeAssessment(
        reference: reference,
        wellness: coach ? null : _local,
        schedule: _plans,
        historyComplete: coach && _plans.isNotEmpty,
      );
      if (!active || token != _revision) return;
      final completed = await service.sessionsAt(next.reference);
      if (!active || token != _revision) return;
      _sessions ??= List.unmodifiable(completed.reversed);
      _report = next;
      state = AnalysisState.ready;
    } catch (_) {
      if (!active || token != _revision) return;
      state = AnalysisState.failed;
    }
    notifyListeners();
  }

  AthleteMusclePeriod _period(int days) {
    final end = report!.reference.add(const Duration(microseconds: 1));
    return days == 0
        ? AthleteMusclePeriod.allTime(end)
        : AthleteMusclePeriod.custom(end.subtract(Duration(days: days)), end);
  }

  AthleteStrengthProgress strength(String id, int days) {
    _checkReady();
    return _strength.putIfAbsent((id, days), () {
      if (days == 0 && report!.strength.containsKey(id)) {
        return report!.strength[id]!;
      }
      final period = _period(days);
      return AthleteStrengthProgress(
        exerciseId: id,
        points:
            report!.strength[id]?.points.where(
              (p) => period.contains(p.recordedAt),
            ) ??
            const [],
      );
    });
  }

  Future<MuscleDetail> muscles(
    int days,
  ) => _muscles.putIfAbsent(days, () async {
    _checkReady();
    final period = _period(days);
    final revision = _revision;
    final samples = await service.samplesAt(report!.reference);
    if (!active || revision != _revision) throw StateError('Expired analysis');
    final catalog = {for (final d in service.catalog.details) d.id: d.exercise};
    const analyzer = AthleteMuscleAnalyzer();
    final summary = analyzer.analyze(
      samples: samples,
      exercises: catalog.values,
      period: period,
    );
    final grouped = <String, List<AthleteSetSample>>{};
    for (final sample in samples) {
      if (catalog[sample.exerciseId]?.muscleGroup != null &&
          period.contains(sample.performedAt)) {
        (grouped[sample.exerciseId] ??= []).add(sample);
      }
    }
    final details = <Exercise, MuscleTotals>{};
    for (final entry in grouped.entries) {
      final exercise = catalog[entry.key]!;
      final totals = analyzer
          .analyze(samples: entry.value, exercises: [exercise], period: period)
          .total
          .current;
      if (totals.sets > 0) details[exercise] = totals;
    }
    return (
      summary: summary,
      exercises: Map<Exercise, MuscleTotals>.unmodifiable(details),
    );
  });
  Future<AthleteForecastReport> forecast(String id, int days) =>
      _forecast.putIfAbsent((id, days), () async {
        _checkReady();
        final revision = _revision;
        final target = goal(id);
        final value = await service.analyzeForecast(
          exerciseId: id,
          reference: report!.reference,
          horizon: Duration(days: days),
          wellness: coach ? null : _local,
          schedule: _plans,
          historyComplete: coach && _plans.isNotEmpty,
          goalKg: target,
        );
        if (!active || revision != _revision || target != goal(id)) {
          throw StateError('Expired forecast');
        }
        _issued[(id, days)] = value;
        return value;
      });
  double? goal(String id) => active ? _local._goals[id] : null;
  void saveGoal(String id, double? kg) {
    if (!active || coach || !exercises.containsKey(id)) return;
    if (kg == null) {
      _local._goals.remove(id);
    } else if (kg.isFinite && kg > 0) {
      _local._goals[id] = kg;
    } else {
      return;
    }
    _local._goalChanges.value = (id, kg);
  }

  void _goalChanged() {
    if (!active) return;
    final id = _local._goalChanges.value!.$1;
    _forecast.removeWhere((k, v) => k.$1 == id);
    _issued.removeWhere((k, v) => k.$1 == id);
    notifyListeners();
  }

  void saveReport(AthleteWellness r) {
    if (!active || coach || r.memberId != memberId) return;
    _local.add(r);
  }

  ScenarioComparison compare(
    AthleteForecastReport result,
    List<AthleteScenario> alternatives,
  ) {
    _checkReady();
    final key = (
      result.forecast.exerciseId,
      result.forecast.input.horizon.inDays,
    );
    if (result.comparison == null || _issued[key] != result) {
      throw StateError('Scenario unavailable');
    }
    return const AthleteScenarioEngine().compare(
      forecast: result.forecast,
      initial: result.comparison!.baseline.initial,
      scenarios: alternatives,
      response: result.response,
      goal: result.goal,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _invalidate();
    _local.removeListener(_changed);
    _local._goalChanges.removeListener(_goalChanged);
    session.removeListener(_changed);
    _store.removeListener(_changed);
    service.catalog.removeListener(_changed);
    super.dispose();
  }
}

typedef MuscleDetail = ({
  AthleteMuscleAnalysis summary,
  Map<Exercise, MuscleTotals> exercises,
});
