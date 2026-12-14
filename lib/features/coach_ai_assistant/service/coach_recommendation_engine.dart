import '../../coach/main/model/coach_navigation_tab.dart';
import '../../home/model/gym_occupancy.dart';
import '../data/coach_program_equipment_source.dart';
import '../model/coach_assistant_context.dart';
import '../model/coach_assistant_response.dart';
import '../model/coach_athlete_evaluation.dart';
import '../model/coach_capacity_analysis.dart';
import '../model/coach_machine_evaluation.dart';
import '../model/coach_recommendation.dart';

typedef _Category = RecommendationCategory;
typedef _Priority = ReviewPriority;
typedef _Source = BriefingSource;

/// One accumulator per briefing. Only related signals with the same evidence
/// kind and subject share a review. Priority is ordinal, never a probability.
final class CoachRecommendationEngine {
  CoachRecommendationEngine(this.scope, this.reference);

  final CoachAssistantScope scope;
  final DateTime reference;
  final _items = <String, CoachRecommendation>{};

  List<CoachRecommendation> ranked() {
    scope.check();
    return _items.values.toList()..sort((a, b) {
      final order = a.priority.index.compareTo(b.priority.index);
      if (order != 0) return order;
      final kind = a.kind.index.compareTo(b.kind.index);
      return kind == 0 ? a.id.compareTo(b.id) : kind;
    });
  }

  void _add(_Category category, _Priority priority, String reason,
      _Source source, DateTime at, Map<String, Object> metrics, {
    String? member,
    String? machine,
    String event = '',
    EvidenceKind kind = EvidenceKind.observed,
    AssistantCoverage coverage = AssistantCoverage.sufficient,
    AssistantText? detail,
  }) {
    scope.check();
    final id = [
      scope.gymId, scope.coachId, scope.generation.toString(), category.name,
      kind.name, member ?? '', machine ?? '', event,
    ].map(Uri.encodeComponent).join('/');
    final old = _items[id];
    final retain = old != null && old.priority.index <= priority.index;
    final tab = member != null ? CoachNavigationTab.members
        : machine != null || source == _Source.machines ? CoachNavigationTab.gym
        : source == _Source.athletes ? CoachNavigationTab.members
        : CoachNavigationTab.home;
    _items[id] = CoachRecommendation(
      scope: scope,
      id: id,
      category: category,
      priority: retain ? old.priority : priority,
      reason: retain ? old.reason : reason,
      kind: kind,
      analyzedAt: reference,
      target: (tab: tab, memberId: member, machineId: machine),
      evidence: [
        ...?old?.evidence,
        (source: source, analyzedAt: at, coverage: coverage,
          detail: detail ?? AssistantText('coach.evidence.$reason', metrics)),
      ],
    );
  }

  void gap(BriefingSource source, AssistantCoverage coverage, {
    String? member, String? machine, String? signal, DateTime? at,
  }) {
    _add(_Category.missingData, _Priority.insufficientData, 'missingData',
        source, at ?? reference, {
          'source': source.name, 'coverage': coverage.name,
          if (signal != null) 'signal': signal,
        }, member: member, machine: machine, event: source.name,
        coverage: coverage, kind: EvidenceKind.missing);
  }

  void athlete(CoachAthleteEvaluation report) {
    if (!identical(report.scope, scope)) throw StateError('Mixed athletes');
    final seen = <AthleteSignal>{};
    for (final f in report.findings) {
      if (f.coverage != AssistantCoverage.sufficient && seen.add(f.signal)) {
        gap(_Source.athletes, f.coverage, member: report.memberId,
            signal: f.signal.name, at: report.analyzedAt);
      }
      if (f.coverage == AssistantCoverage.missing) continue;
      final gain = f.group == AthleteGroup.progressing;
      if (!f.needsReview && !gain) continue;
      final category = switch (f.signal) {
        AthleteSignal.attendance => _Category.attendance,
        AthleteSignal.plateau when f.group == AthleteGroup.possiblePlateau =>
          _Category.plateau,
        AthleteSignal.trainingLoad || AthleteSignal.fatigue => _Category.trainingLoad,
        _ => _Category.performance,
      };
      final priority = gain ? _Priority.information
          : f.group == AthleteGroup.attendanceDown ||
              f.group == AthleteGroup.movingAwayFromGoal ? _Priority.high
          : f.signal == AthleteSignal.untrained || f.signal == AthleteSignal.leastTrained
              ? _Priority.followUp : _Priority.medium;
      _add(category, priority, f.group?.name ?? f.signal.name,
          _Source.athletes, report.analyzedAt, const {},
          member: report.memberId, coverage: f.coverage, detail: f.finding,
          event: gain ? 'progress' : f.metrics['exerciseId']?.toString() ?? '');
    }
  }

  void machine(MachineEvaluation m) {
    if (!identical(m.scope, scope)) throw StateError('Mixed machines');
    final id = m.machineId;
    final has = m.groups.contains;
    final fault = has(MachineGroup.openFault) || has(MachineGroup.faulty);
    final overdue = has(MachineGroup.overdue);
    final planned = overdue || has(MachineGroup.upcoming);
    final critical = m.reasons.contains('risk.critical');
    final metrics = <String, Object>{
      'status': m.status.name,
      'reasons': List.unmodifiable(m.reasons),
      if (m.indicator case final value?) 'indicator': value,
      if (m.observedChange case final delta?) 'observedChange': delta,
    };
    if (fault) {
      _add(_Category.fault, _Priority.urgentTechnical, 'openFault',
          _Source.machines, m.asOf, {...metrics, 'faultIds': m.openFaultIds},
          machine: id);
    } else if (critical || has(MachineGroup.risingIndicator) ||
        has(MachineGroup.recurringFaults) ||
        (has(MachineGroup.priorityReview) && !planned)) {
      final priority = critical || has(MachineGroup.priorityReview);
      _add(_Category.risk, priority ? _Priority.high : _Priority.medium,
          critical ? 'criticalIndicator' : priority ? 'technicalReview' :
              has(MachineGroup.recurringFaults) ? 'recurringFaults' : 'indicatorRise',
          _Source.machines, m.asOf, metrics, machine: id, coverage: m.coverage);
    }
    if (planned) {
      _add(_Category.maintenance, overdue ? _Priority.high : _Priority.followUp,
          overdue ? 'overdue' : 'upcoming', _Source.machines, m.asOf, {
            'overdueIds': List.unmodifiable(m.overdueIds),
            'scheduled': m.scheduled,
            if (m.nextPlannedAt case final date?) 'nextPlannedAt': date,
            'maintenancePriority': m.maintenancePriority.name,
            if (m.recommendedAt case final date?) 'recommendedAt': date,
            if (m.usage case final usage?) 'usageMinutes': usage.inMinutes,
            if (m.intenseDays case final days?) 'intenseDays': days,
            'usageTrend': m.usageTrend.name,
          }, machine: id, coverage: m.coverage);
    }
    final highCost = m.reasons.contains('performance.highCost') ||
        m.reasons.contains('performance.repeatedHighCost');
    if (m.recordedCosts.isNotEmpty) {
      _add(_Category.maintenanceCost, highCost ? _Priority.medium : _Priority.information,
          highCost ? 'costReview' : 'recordedCosts', _Source.machines, m.asOf,
          {'amountsByCurrency': m.recordedCosts, 'recordIds': List.unmodifiable(m.costRecordIds)},
          machine: id, coverage: m.coverage);
    }
    if (!fault && has(MachineGroup.projectedRise)) {
      _add(_Category.risk, _Priority.followUp, 'projectedIndicatorRise',
          _Source.machines, m.asOf, {
            for (final entry in m.outlook.entries)
              if (entry.value.changeFromNow case final delta?)
                'changeDays${entry.key.days}': delta,
          }, machine: id, kind: EvidenceKind.forecast, coverage: m.coverage);
    }
    if (has(MachineGroup.insufficientData)) {
      gap(_Source.machines, m.coverage, machine: id, at: m.asOf,
          signal: 'machineAnalysis');
    }
  }

  void capacity(CoachCapacityAnalysis data) {
    if (!identical(data.scope, scope)) throw StateError('Mixed capacity');
    final now = data.current;
    if (now?.ratio case final ratio?) {
      final high = GymOccupancyLevelExtension.fromRatio(ratio) == GymOccupancyLevel.high;
      _add(_Category.occupancy, high ? _Priority.medium : _Priority.information,
          high ? 'busyNow' : 'occupancyNow', _Source.capacity, now!.updatedAt, {
            'ratio': ratio, 'source': now.source.name,
            if (data.available case final available?) 'available': available,
            if (data.occupied case final occupied?) 'occupied': occupied,
            if (data.unavailable case final unavailable?) 'unavailable': unavailable,
          });
    }
    for (final id in data.constrainedNow) {
      final group = data.equipment[id]!;
      _add(_Category.capacity, _Priority.medium, 'noAvailableEquipment',
          _Source.capacity, group.usage.updatedAt, {
            'groupId': id, 'faulty': group.faulty,
            'occupied': group.usage.occupiedCount,
            'underMaintenance': group.underMaintenance,
            'estimated': group.usage.isEstimated,
          }, event: id);
    }
    final today = data.today;
    if (today == null) return;
    for (final slot in data.upcoming) {
      if (slot.at.year != reference.year || slot.at.month != reference.month ||
          slot.at.day != reference.day) {
        continue;
      }
      final busy = slot.forecast.level == GymOccupancyLevel.high;
      if (busy) {
        _add(_Category.occupancy, _Priority.medium, 'planCoachSupport',
            _Source.capacity, today.generatedAt, {
              'at': slot.at, 'percent': slot.forecast.gymPercent,
            }, kind: EvidenceKind.forecast);
      }
      for (final id in slot.constrainedGroups) {
        final group = data.equipment[id]!;
        final loss = busy && group.faulty > 0;
        _add(_Category.capacity, _Priority.medium,
            loss ? 'busyWithFaults' : 'possibleConstraint',
            _Source.capacity, today.generatedAt, {
              'groupId': id, 'at': slot.at, 'faultyNow': group.faulty,
              'inventoryAt': group.usage.updatedAt,
              'gymPercent': slot.forecast.gymPercent,
              if (slot.forecast.equipmentPercent[id] case final value?)
                'equipmentPercent': value,
            }, event: id, kind: EvidenceKind.forecast);
      }
    }
  }

  void program(ProgramEquipment link, CoachCapacityAnalysis data) {
    if (!identical(link.scope, scope) || !identical(data.scope, scope)) {
      throw StateError('Mixed program');
    }
    for (final id in link.groupIds) {
      final group = data.equipment[id];
      if (group == null) {
        gap(_Source.programEquipment, AssistantCoverage.missing,
            member: link.memberId, signal: 'unknownGroup');
      } else if (group.usage.availableCount == 0) {
        _add(_Category.capacity, _Priority.medium, 'programEquipmentUnavailable',
            _Source.programEquipment, link.updatedAt, {
              'programId': link.programId, 'groupId': id,
              'usageAt': group.usage.updatedAt, 'estimated': group.usage.isEstimated,
              'available': group.usage.availableCount,
            }, member: link.memberId, event: id);
      }
    }
  }
}
