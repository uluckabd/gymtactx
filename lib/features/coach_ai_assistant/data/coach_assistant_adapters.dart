import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../athlete_intelligence/controller/athlete_controller.dart';
import '../../athlete_intelligence/data/coach_athlete_demo_repository.dart';
import '../../coach/dashboard/data/mock_coach_dashboard_repository.dart';
import '../../coach/dashboard/model/coach_dashboard_model.dart';
import '../../home/data/home_mock_data.dart';
import '../../home/model/gym_occupancy_forecast.dart';
import '../../machine_intelligence/controller/machine_controller.dart';
import '../../machine_intelligence/model/gym_machine_economic_summary.dart';
import '../../machine_intelligence/model/machine_maintenance_record.dart';
import '../../machine_intelligence/model/machine_risk_assessment.dart';
import '../model/coach_assistant_context.dart';
import 'coach_assistant_sources.dart';

Future<void> _waitForAnalysis(Listenable source, bool Function() pending) async {
  if (!pending()) return;
  final done = Completer<void>();
  void changed() {
    if (!pending() && !done.isCompleted) done.complete();
  }

  source.addListener(changed);
  try {
    await done.future.timeout(const Duration(seconds: 15));
  } finally {
    source.removeListener(changed);
  }
}

final class DemoAssistantAthletes implements AssistantAthleteSource {
  DemoAssistantAthletes(this.repository);
  final CoachAthleteDemoRepository repository;

  Set<String> assignedIds(CoachAssistantScope scope) {
    if (!scope.matches(repository.session) ||
        !scope.isDemo ||
        !repository.active ||
        repository.gymId != scope.gymId ||
        repository.coachId != scope.coachId) {
      throw StateError('Invalid athlete scope');
    }
    final ids = <String>{};
    final ambiguous = <String>{};
    for (final member in repository.members.where(repository.allows)) {
      if (member.id.trim().isEmpty || !ids.add(member.id)) {
        ambiguous.add(member.id);
      }
    }
    return ids..removeAll(ambiguous);
  }

  Future<T> readMember<T>(
    CoachAssistantScope scope,
    String id,
    Future<T> Function(AthleteController) read,
  ) async {
    if (!assignedIds(scope).contains(id)) throw StateError('Unassigned member');
    final member = repository.members.singleWhere((m) => m.id == id);
    final controller = repository.open(member);
    try {
      await _waitForAnalysis(
        controller,
        () => controller.active && controller.state == AnalysisState.loading,
      );
      scope.check();
      if (controller.report?.memberId != id || !repository.allows(member)) {
        throw StateError('Unavailable assessment');
      }
      final value = await read(controller);
      scope.check();
      if (!controller.active) throw StateError('Inactive assessment');
      return value;
    } finally {
      controller.dispose();
    }
  }

  @override
  Future<AssistantResult<AthleteOverview>> load(
    CoachAssistantScope scope,
    DateTime reference,
    Set<String> memberIds,
  ) async {
    final ids = assignedIds(scope);
    final summaries = <AthleteSummary>[];
    final denied = !ids.containsAll(memberIds);
    var failed = false;
    for (final id in ids.where(memberIds.contains)) {
      try {
        summaries.add(await readMember<AthleteSummary>(scope, id, (c) async {
          final report = c.report!;
          final since = report.adherence.sinceLastWorkout;
          return (
            memberId: id,
            analyzedAt: report.reference,
            lastWorkoutAt: since == null ? null : report.reference.subtract(since),
            sessions28Days: report.training.last28.current.sessions,
            attendancePercent: report.adherence.monthly.current.attendancePercent,
          );
        }));
      } catch (_) {
        scope.check();
        failed = true;
      }
    }
    final incomplete = summaries.length != memberIds.length ||
        summaries.any((a) => a.attendancePercent == null);
    return AssistantResult(
      scope,
      ids.isEmpty ? AssistantCoverage.missing :
          incomplete ? AssistantCoverage.partial : AssistantCoverage.sufficient,
      data: AthleteOverview(ids, summaries),
      issue: denied ? AssistantIssue.accessDenied :
          failed ? AssistantIssue.loadFailed :
          ids.isEmpty ? AssistantIssue.missing :
          incomplete ? AssistantIssue.incomplete : null,
    );
  }
}

final class DashboardAssistantGym implements AssistantGymSource {
  DashboardAssistantGym(this.repository);
  final MockCoachDashboardRepository repository;
  CoachAssistantScope? _owner;
  DateTime? _day;
  List<GymOccupancyForecast> _week = const [];
  final _pending = <CoachAssistantScope, Future<CoachDashboardModel>>{};

  List<GymOccupancyForecast> week(CoachAssistantScope scope, DateTime date) {
    scope.check();
    if (!scope.isDemo) throw StateError('Demo only');
    final day = DateTime(date.year, date.month, date.day);
    if (!identical(_owner, scope) || _day != day) {
      final forecasts = const HomeMockData().getOccupancyForecasts(scope.gymId);
      if (forecasts.any((f) => f.gymId != scope.gymId)) {
        throw StateError('Invalid forecast');
      }
      _week = List.unmodifiable(forecasts);
      _owner = scope;
      _day = day;
    }
    return _week;
  }

  Future<CoachDashboardModel> snapshot(CoachAssistantScope scope) async {
    scope.check();
    if (!scope.isDemo) throw StateError('Demo only');
    final request = _pending.putIfAbsent(scope,
        () => repository.fetchDashboard(gymId: scope.gymId));
    try {
      final dashboard = await request;
      scope.check();
      if (dashboard.gymId != scope.gymId) throw StateError('Invalid dashboard');
      return dashboard;
    } finally {
      if (identical(_pending[scope], request)) _pending.remove(scope);
    }
  }

  @override
  Future<AssistantResult<GymSummary>> load(
    CoachAssistantScope scope,
    DateTime reference,
  ) async {
    final dashboard = await snapshot(scope);
    final forecast = week(scope, reference)
        .where((f) => f.weekday == reference.weekday).firstOrNull;
    final hourly = <int, double>{
      if (forecast != null)
        for (final h in forecast.hourlyForecasts) h.hour: h.occupancyPercentage,
    };
    final partial = hourly.isEmpty || dashboard.gymCapacity <= 0;
    return AssistantResult(
      scope,
      partial ? AssistantCoverage.partial : AssistantCoverage.sufficient,
      updatedAt: dashboard.occupancyUpdatedAt,
      issue: partial ? AssistantIssue.incomplete : null,
      data: (
        occupancy: dashboard.currentOccupancy,
        capacity: dashboard.gymCapacity,
        isOpen: dashboard.isOpen,
        forecastGeneratedAt: forecast?.generatedAt,
        hourlyPercent: Map<int, double>.unmodifiable(hourly),
      ),
    );
  }
}

final class IntelligenceAssistantMachines implements AssistantMachineSource {
  IntelligenceAssistantMachines(this.controller);
  final MachineController controller;

  bool valid(CoachAssistantScope scope) {
    final store = controller.store;
    final faults = controller.faults;
    return scope.active && controller.active &&
        store.gymId == scope.gymId && store.isDemo == scope.isDemo &&
        faults.isCurrent() && faults.coachId == scope.coachId &&
        faults.gymId == scope.gymId;
  }

  Future<T> withSummary<T>(
    CoachAssistantScope scope,
    T Function(GymMachineEconomicSummary) read,
  ) async {
    final store = controller.store;
    if (!valid(scope)) throw StateError('Invalid machine scope');
    // MachineController coalesces store notifications in a microtask.
    await Future<void>.delayed(Duration.zero);
    await _waitForAnalysis(controller, () =>
        valid(scope) && controller.summary == null && !controller.failed);
    final summary = controller.summary;
    if (!valid(scope) || controller.failed || summary == null ||
        summary.gymId != scope.gymId || summary.isDemo != scope.isDemo ||
        summary.machines.length != store.inventory.totalCount ||
        summary.machines.any((item) =>
            store.inventory.getMachine(item.machineId)?.gymId != scope.gymId ||
            !identical(controller.find(item.machineId), item))) {
      throw StateError('Machine analysis unavailable');
    }
    return read(summary);
  }

  @override
  Future<AssistantResult<List<MachineSummary>>> load(
    CoachAssistantScope scope,
    DateTime reference,
  ) => withSummary(scope, (summary) {
    final store = controller.store;
    final faults = controller.faults;
    final items = <MachineSummary>[];
    for (final item in summary.machines) {
      final id = item.machineId;
      if (store.inventory.getMachine(id)?.gymId != scope.gymId) continue;
      final since = item.usage.sinceLastUse;
      items.add((
        machineId: id,
        utilization: item.utilization,
        riskScore: item.risk.score.value,
        lastUsedAt: since == null ? null : summary.period.end.subtract(since),
        recommendedMaintenanceAt: item.maintenance.recommendedAt,
        upcoming: List<AssistantMaintenance>.unmodifiable([
          for (final r in item.maintenance.records)
            if (r.status == MachineMaintenanceStatus.scheduled &&
                r.gymId == scope.gymId && r.machineId == id &&
                r.isDemo == scope.isDemo && !r.scheduledAt.isBefore(reference))
              (id: r.id, scheduledAt: r.scheduledAt),
        ]),
        openFaultIds: List<String>.unmodifiable([
          for (final fault in faults.faults)
            if (fault.gymId == scope.gymId &&
                fault.machineId == id && !fault.isResolved) fault.id,
        ]),
        forecast: List<({DateTime date, Duration? expectedUsage})>.unmodifiable([
          for (final point in item.forecast.series[RiskScenario.current] ??
              const <MachineRiskPoint>[])
            if (point.kind == RiskPointKind.projected)
              (date: point.date, expectedUsage: point.expectedUsage),
        ]),
      ));
    }
    final partial = items.length != store.inventory.totalCount ||
        items.any((m) => m.utilization == null || m.riskScore == null);
    return AssistantResult(
      scope,
      items.isEmpty ? AssistantCoverage.missing :
          partial ? AssistantCoverage.partial : AssistantCoverage.sufficient,
      updatedAt: summary.period.end,
      issue: items.isEmpty ? AssistantIssue.missing :
          partial ? AssistantIssue.incomplete : null,
      data: List<MachineSummary>.unmodifiable(items),
    );
  });
}
