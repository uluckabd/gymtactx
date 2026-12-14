import '../../machine_intelligence/model/machine_risk_assessment.dart';
import '../data/coach_assistant_adapters.dart';
import '../data/assistant_provider.dart';
import '../model/assistant_chat.dart';
import '../model/coach_assistant_context.dart';
import '../model/coach_assistant_response.dart';
import '../model/coach_athlete_evaluation.dart';
import '../model/coach_machine_evaluation.dart';
import 'coach_assistant_service.dart';

/// Request-local evidence. Only the numeric projection goes to the provider.
final class AssistantQueryAnalysis implements AssistantAnalysisTool {
  AssistantQueryAnalysis(this.service, this.query);

  final CoachAssistantService service;
  @override
  final ChatQuery query;
  final facts = <ChatFact>[];
  final series = <ChatSeries>[];
  final references = <ChatSource>[];
  final findings = <AssistantText>[];
  final reviews = <AssistantText>[];
  AssistantCoverage coverage = AssistantCoverage.sufficient;

  void _fact(String id, DateTime at, ChatMetric metric, num value, {
    bool forecast = false, String? label, int? days, int? hour,
  }) {
    if (!value.isFinite) return;
    facts.add(ChatFact(
      (category: query.intent.category, id: id, at: at, forecast: forecast),
      (metric: metric, value: value), label: label, days: days, hour: hour,
    ));
  }

  T _require<T extends Object>(AssistantResult<T> result) {
    service.scope.check();
    if (!identical(result.scope, service.scope) ||
        result.issue == AssistantIssue.accessDenied) {
      throw ChatStatus.denied;
    }
    if (result.coverage == AssistantCoverage.failed) throw ChatStatus.failed;
    if (result.coverage != AssistantCoverage.sufficient) coverage = result.coverage;
    return result.data ?? (throw ChatStatus.insufficient);
  }

  @override
  AssistantSummaryInput summary(Future<void> cancelled) {
    service.scope.check();
    return AssistantSummaryInput(query.intent, coverage,
        facts.map((f) => f.value), cancelled);
  }

  @override
  Future<void> load() async {
    service.scope.check();
    switch (query.intent) {
      case ChatIntent.briefing:
      case ChatIntent.priorities:
        final report = await service.briefing.today();
        final sources = report.sources.values;
        if (!sources.any((s) => s == AssistantCoverage.sufficient ||
            s == AssistantCoverage.partial)) {
          throw sources.contains(AssistantCoverage.failed)
              ? ChatStatus.failed : ChatStatus.insufficient;
        }
        if (sources.any((s) => s != AssistantCoverage.sufficient)) {
          coverage = AssistantCoverage.partial;
        }
        final important = report.important.toList();
        final id = service.scope.gymId;
        if (important.isNotEmpty || coverage == AssistantCoverage.sufficient) {
          _fact(id, report.reference, ChatMetric.reviews, important.length);
        }
        if (query.intent == ChatIntent.briefing) {
          if (report.membersToReview.isNotEmpty) {
            _fact(id, report.reference, ChatMetric.members, report.membersToReview.length);
          }
          if (report.capacity?.current case final current?) {
            if (current.people case final people?) {
              _fact(id, current.updatedAt, ChatMetric.people, people);
            }
          }
        }
        for (final item in important) {
          final target = item.target;
          final record = target.memberId ?? target.machineId ?? id;
          for (final e in item.evidence) {
            references.add((
              category: target.memberId != null ? AssistantCategory.athlete :
                  target.machineId != null ? AssistantCategory.machine : AssistantCategory.gym,
              id: record, at: e.analyzedAt, forecast: false,
            ));
          }
          findings.add(AssistantText('chat.priority', {
            'record': record, 'reason': item.reason,
          }));
          findings.add(item.priorityReason);
          reviews.add(item.suggestedReview);
        }
      case ChatIntent.performance:
      case ChatIntent.plateau:
      case ChatIntent.attendance:
      case ChatIntent.comparison:
        await _athlete(query.member!);
        if (query.other case final other?) await _athlete(other);
      case ChatIntent.machine:
      case ChatIntent.maintenance:
      case ChatIntent.faults:
      case ChatIntent.risk:
      case ChatIntent.costs:
        await _machines();
      case ChatIntent.occupancy:
      case ChatIntent.equipment:
        await _capacity();
      case ChatIntent.unsupported:
        throw ChatStatus.unsupported;
    }
    if (facts.isEmpty && findings.isEmpty) throw ChatStatus.insufficient;
  }

  Future<void> _athlete(String id) async {
    final service = this.service.athleteAnalysis;
    if (service == null) throw ChatStatus.denied;
    final days = query.days ?? 30;
    final window = AthleteWindow.values.where((w) => w.days == days).firstOrNull;
    if (window == null || (query.intent == ChatIntent.attendance && days == 90) ||
        (query.intent == ChatIntent.plateau && query.days != null)) {
      throw ChatStatus.unsupported;
    }
    final report = _require(await service.member(id, window: window));
    final start = facts.length;
    for (final f in report.findings) {
      final relevant = switch (query.intent) {
        ChatIntent.plateau => f.signal == AthleteSignal.plateau,
        ChatIntent.attendance => f.signal == AthleteSignal.attendance,
        _ => f.signal == AthleteSignal.strength ||
            (f.signal == AthleteSignal.attendance && f.days == days),
      };
      if (!relevant || f.coverage == AssistantCoverage.missing) continue;
      final metrics = f.metrics;
      if (metrics['strengthSamples'] case final List<ChatSample> samples) {
        if (samples.length > 1) {
          series.add(ChatSeries(ChatTrend.strength, id,
              metrics['exerciseId'] as String, samples));
        }
      }
      void metric(String key, ChatMetric type) {
        if (metrics[key] case final num value) {
          _fact(id, report.analyzedAt, type, value, days: f.days,
              label: metrics['exerciseId'] as String?);
        }
      }
      if (f.signal == AthleteSignal.plateau) {
        metric('sessionsWithoutGain', ChatMetric.plateau);
        findings.add(AssistantText('chat.plateauStatus', metrics));
      } else {
        metric('changePercent', ChatMetric.strengthChange);
        metric('sessions', ChatMetric.sessions);
        metric('attendancePercent', ChatMetric.attendance);
        metric('changePoints', ChatMetric.attendanceChange);
      }
      findings.add(f.finding);
      if (f.needsReview) reviews.add(f.recommendation);
    }
    if (facts.length == start) throw ChatStatus.insufficient;
  }

  Future<void> _machines() async {
    final service = this.service.machineAnalysis;
    if (service == null) throw ChatStatus.denied;
    final id = query.machine;
    final items = id == null
        ? _require(await service.overview()).machines.values
        : [_require(await service.machine(id))];
    for (final m in items) {
      final key = m.machineId;
      final at = m.asOf;
      final response = m.response();
      switch (query.intent) {
        case ChatIntent.costs:
          for (final cost in m.recordedCosts.entries) {
            _fact(key, at, ChatMetric.cost, cost.value, label: cost.key);
            final source = this.service.machines;
            if (source is IntelligenceAssistantMachines && source.valid(this.service.scope)) {
              final item = source.controller.find(key);
              final monthly = item?.costs.currencies[cost.key]?.monthly;
              if (item?.risk.asOf == at && monthly != null) {
                series.add(ChatSeries(ChatTrend.cost, key, cost.key, [
                  for (final p in monthly)
                    (date: p.period.start, value: p.missing > 0 ? null : p.recorded),
                ]));
              }
            }
          }
        case ChatIntent.risk:
          final horizon = RiskPeriod.values.where((p) =>
              p.days == (query.days ?? 7)).firstOrNull;
          if (horizon == null) throw ChatStatus.unsupported;
          final point = m.outlook[horizon];
          if (point == null || point.requiresRelease) continue;
          final value = switch (query.scenario) {
            ChatScenario.baseline => point.baseline,
            ChatScenario.maintained => point.maintenanceDone,
            ChatScenario.delayed => point.maintenanceDelayed,
          };
          if (value == null) continue;
          _fact(key, at, ChatMetric.projectedIndicator, value,
              days: horizon.days, forecast: true);
          if (m.indicator case final current?) {
            _fact(key, at, ChatMetric.indicator, current);
            if (query.scenario == ChatScenario.baseline) {
              series.add(ChatSeries(ChatTrend.risk, key, '', [
                (date: at, value: current),
                for (final e in m.outlook.entries)
                  if (e.key.days <= horizon.days)
                    (date: e.value.date, value: e.value.baseline),
              ]));
            }
          }
          findings.addAll(response.findings.where((f) =>
              f.parameters['days'] == horizon.days));
        case ChatIntent.maintenance:
          _fact(key, at, ChatMetric.maintenance, m.scheduled.length,
              label: m.maintenancePriority.name);
          findings.add(AssistantText('chat.serviceDates', {
            'machineId': key, 'overdue': m.groups.contains(MachineGroup.overdue),
            if (m.nextPlannedAt case final date?) 'planned': date,
            if (m.recommendedAt case final date?) 'recommended': date,
          }));
        default:
          _fact(key, at, ChatMetric.faults, m.openFaultIds.length,
              label: m.status.name);
          findings.add(response.summary);
          if (query.intent == ChatIntent.machine) {
            if (m.indicator case final value?) _fact(key, at, ChatMetric.indicator, value);
            if (m.usage case final usage?) {
              _fact(key, at, ChatMetric.usageHours, usage.inMinutes / 60);
            }
          }
      }
      if (m.groups.contains(MachineGroup.priorityReview) ||
          query.intent == ChatIntent.maintenance) {
        reviews.addAll(response.recommendations);
      }
    }
  }

  Future<void> _capacity() async {
    final service = this.service.capacityAnalysis;
    if (service == null) throw ChatStatus.denied;
    final data = _require(await service.analyze());
    final id = data.scope.gymId;
    final equipment = query.intent == ChatIntent.equipment;
    final groupKey = query.machine == null ? null :
        (this.service.machines as IntelligenceAssistantMachines)
            .controller.store.inventory.getMachine(query.machine!)?.name.trim().toLowerCase();
    if (query.machine != null && groupKey == null) throw ChatStatus.machineNotFound;
    if (query.period == ChatPeriod.current) {
      if (equipment) {
        for (final usage in data.equipment.values.map((e) => e.usage)) {
          if (groupKey != null && usage.equipmentId != groupKey) continue;
          _fact(usage.equipmentId, usage.updatedAt, ChatMetric.occupied, usage.occupiedCount);
          _fact(usage.equipmentId, usage.updatedAt, ChatMetric.available, usage.availableCount);
          _fact(usage.equipmentId, usage.updatedAt, ChatMetric.unavailable, usage.unavailableCount);
        }
      } else if (data.current case final now?) {
        if (now.ratio case final ratio?) _fact(id, now.updatedAt, ChatMetric.occupancy, ratio * 100);
        if (now.people case final count?) _fact(id, now.updatedAt, ChatMetric.people, count);
        if (now.capacity case final max?) _fact(id, now.updatedAt, ChatMetric.capacity, max);
      }
      return;
    }
    if (query.period == ChatPeriod.past || (query.days != null && query.days != 7)) {
      throw ChatStatus.unsupported;
    }
    final days = query.days == 7 ? data.week.values :
        [if (query.period == ChatPeriod.tomorrow) data.tomorrow else data.today].nonNulls;
    for (final day in days) {
      for (final p in day.points) {
        if (query.period == ChatPeriod.future &&
            day.weekday == data.reference.weekday && p.hour <= data.reference.hour) {
          continue;
        }
        if (equipment) {
          for (final group in p.equipmentPercent.entries) {
            if (groupKey != null && group.key != groupKey) continue;
            _fact(group.key, day.generatedAt, ChatMetric.forecast, group.value,
                label: day.weekday.toString(), hour: p.hour, forecast: true);
          }
        } else {
          _fact(id, day.generatedAt, ChatMetric.forecast, p.gymPercent,
              label: day.weekday.toString(), hour: p.hour, forecast: true);
        }
      }
    }
  }
}
