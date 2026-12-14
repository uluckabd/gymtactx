import '../data/coach_program_equipment_source.dart';
import '../model/coach_assistant_context.dart';
import '../model/coach_athlete_evaluation.dart';
import '../model/coach_capacity_analysis.dart';
import '../model/coach_daily_briefing.dart';
import '../model/coach_machine_evaluation.dart';
import '../model/coach_recommendation.dart';
import 'coach_athlete_analysis_service.dart';
import 'coach_capacity_service.dart';
import 'coach_machine_analysis_service.dart';
import 'coach_recommendation_engine.dart';

final class CoachDailyBriefingService {
  CoachDailyBriefingService({
    required this.scope,
    required this.athletes,
    required this.machines,
    required this.capacity,
    this.programs,
  });

  final CoachAssistantScope scope;
  final CoachAthleteAnalysisService? athletes;
  final CoachMachineAnalysisService? machines;
  final CoachCapacityService? capacity;
  final CoachProgramEquipmentSource? programs;
  Future<CoachDailyBriefing>? _pending;

  Future<CoachDailyBriefing> today() {
    scope.check();
    return _pending ??= _build().whenComplete(() => _pending = null);
  }

  Future<AssistantResult<T>> _read<T>(
    Future<AssistantResult<T>> Function()? load,
  ) async {
    scope.check();
    if (load == null) return AssistantResult(scope, AssistantCoverage.unavailable);
    try {
      final result = await load().timeout(const Duration(seconds: 30));
      scope.check();
      if (!identical(result.scope, scope)) throw StateError('Mixed source');
      return result;
    } catch (_) {
      scope.check();
      return AssistantResult(scope, AssistantCoverage.failed);
    }
  }

  Future<CoachDailyBriefing> _build() async {
    final reference = DateTime.now();
    final engine = CoachRecommendationEngine(scope, reference);
    final sources = <BriefingSource, AssistantCoverage>{};
    final assigned = <String>{};
    CoachCapacityAnalysis? gym;

    Future<void> section(BriefingSource source,
        Future<AssistantCoverage> Function() load) async {
      AssistantCoverage status;
      try {
        status = await load();
      } catch (_) {
        scope.check();
        status = AssistantCoverage.failed;
      }
      scope.check();
      sources[source] = status;
      if (status != AssistantCoverage.sufficient) engine.gap(source, status);
    }

    await Future.wait<void>([
      section(BriefingSource.machines, () async {
        final result = await _read<CoachMachineOverview>(machines?.overview);
        final data = result.data;
        if (data != null && identical(data.scope, scope)) {
          for (final item in data.machines.values) {
            engine.machine(item);
          }
        }
        return result.coverage;
      }),
      section(BriefingSource.capacity, () async {
        final result = await _read<CoachCapacityAnalysis>(capacity?.analyze);
        final data = result.data;
        if (data != null) {
          engine.capacity(data);
          gym = data;
        }
        return result.coverage;
      }),
      section(BriefingSource.athletes, () async {
        final service = athletes;
        if (service == null) return AssistantCoverage.unavailable;
        final ids = service.assignedIds(scope);
        if (ids.isEmpty) return AssistantCoverage.missing;
        var partial = false;
        for (final id in ids) {
          final result = await _read<CoachAthleteEvaluation>(() => service.member(id));
          final report = result.data;
          if (report == null || report.memberId != id) {
            engine.gap(BriefingSource.athletes, result.coverage, member: id);
            partial = true;
            continue;
          }
          engine.athlete(report);
          assigned.add(id);
          partial |= result.coverage != AssistantCoverage.sufficient;
        }
        if (assigned.isEmpty) return AssistantCoverage.failed;
        return partial ? AssistantCoverage.partial : AssistantCoverage.sufficient;
      }),
    ]);

    await section(BriefingSource.programEquipment, () async {
      final source = programs;
      final data = gym;
      if (source == null || data == null || assigned.isEmpty) {
        return AssistantCoverage.unavailable;
      }
      var matched = 0;
      var failed = false;
      for (final id in assigned) {
        scope.check();
        try {
          final link = await source.load(scope, id).timeout(const Duration(seconds: 10));
          scope.check();
          if (link == null || !identical(link.scope, scope) ||
              link.memberId != id || link.programId.trim().isEmpty) {
            engine.gap(BriefingSource.programEquipment, AssistantCoverage.missing,
                member: id);
            continue;
          }
          engine.program(link, data);
          if (link.groupIds.every(data.equipment.containsKey)) matched++;
        } catch (_) {
          scope.check();
          failed = true;
          engine.gap(BriefingSource.programEquipment, AssistantCoverage.failed,
              member: id);
        }
      }
      if (matched == assigned.length) return AssistantCoverage.sufficient;
      if (matched > 0) return AssistantCoverage.partial;
      return failed ? AssistantCoverage.failed : AssistantCoverage.missing;
    });
    scope.check();
    return CoachDailyBriefing(
      scope: scope,
      reference: reference,
      recommendations: engine.ranked(),
      sources: sources,
      capacity: gym,
    );
  }
}
