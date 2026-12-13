import '../../gym_inventory/model/gym_machine.dart';
import '../data/machine_history_store.dart';
import '../model/machine_history_snapshot.dart';
import '../model/machine_maintenance_analysis.dart';
import '../model/machine_maintenance_policy.dart';
import '../model/machine_maintenance_record.dart';
import '../model/machine_usage_analysis.dart';
import 'machine_fault_analyzer.dart';
import 'machine_usage_analyzer.dart';

class MachineMaintenancePlanner {
  MachineMaintenancePlanner({
    MaintenancePlanningOptions? options,
    this.usageAnalyzer = const MachineUsageAnalyzer(),
  }) : options = options ?? MaintenancePlanningOptions();

  final MaintenancePlanningOptions options;
  final MachineUsageAnalyzer usageAnalyzer;

  Future<MachineMaintenanceAnalysis> load({
    required MachineHistoryStore store,
    required String machineId,
    required DateTime asOf,
    Iterable<MachineMaintenancePolicy> policies = const [],
  }) async {
    final history = await store.loadHistory(
      gymId: store.gymId, machineId: machineId, isDemo: store.isDemo,
    );
    final machine = store.inventory.getMachine(machineId);
    if (!store.isCurrent() || machine == null) {
      throw StateError('Inactive machine scope.');
    }
    return analyze(machine, history, asOf: asOf, policies: policies);
  }

  MachineMaintenanceAnalysis analyze(
    GymMachine machine,
    MachineHistorySnapshot history, {
    required DateTime asOf,
    Iterable<MachineMaintenancePolicy> policies = const [],
  }) {
    if (machine.id != history.machineId || machine.gymId != history.gymId) {
      throw ArgumentError('Invalid machine scope.');
    }
    final selected = <MaintenanceCriterion, MachineMaintenancePolicy>{};
    for (final policy in policies) {
      if (policy.machineId != machine.id || policy.gymId != machine.gymId ||
          policy.isDemo != history.isDemo) {
        throw ArgumentError('Invalid maintenance policy scope.');
      }
      for (final key in MaintenanceCriterion.values) {
        if (!policy.supports(key)) continue;
        final current = selected[key];
        if (current == null || policy.source.index < current.source.index) {
          selected[key] = policy;
        }
      }
    }

    final now = asOf.toUtc();
    final unique = <String, MachineMaintenanceRecord>{};
    for (final record in history.maintenanceRecords) {
      if ((record.recordedAt?.isAfter(now) ?? false) ||
          (record.completedAt?.isAfter(now) ?? false) ||
          (record.startedAt?.isAfter(now) ?? false) ||
          (record.status == MachineMaintenanceStatus.inProgress &&
              (record.startedAt ?? record.scheduledAt).isAfter(now))) {
        continue;
      }
      final prior = unique[record.id];
      if (prior == null || (!prior.isCompleted &&
          record.status.index > prior.status.index)) {
        unique[record.id] = record;
      }
    }
    final records = unique.values.toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    final pending = records.where((r) =>
        r.status == MachineMaintenanceStatus.scheduled).toList();
    final planned = pending.firstOrNull?.scheduledAt;
    final running = records.any((r) => r.status == MachineMaintenanceStatus.inProgress);
    MachineMaintenanceRecord? last;
    for (final record in records) {
      if (record.isCompleted &&
          (last == null || record.completedAt!.isAfter(last.completedAt!))) {
        last = record;
      }
    }
    final completed = last?.completedAt;
    final anchors = selected.values.map((p) => p.commissionedAt?.toUtc())
        .whereType<DateTime>().toSet();
    if (anchors.length > 1 || anchors.any((date) => date.isAfter(now))) {
      throw ArgumentError('Invalid commissioning date.');
    }
    final baseline = completed ?? anchors.firstOrNull;
    final sample = MachineTimeRange(now.subtract(Duration(days: options.sampleDays)), now);
    final span = MachineTimeRange(baseline ?? sample.start, now);
    final data = usageAnalyzer.analyzeWithIntervals(
      history, period: MachineUsagePeriod.custom, asOf: now, custom: span,
    );
    final lookback = now.subtract(const Duration(days: 90));
    final faultStart = records.where((r) => r.isCompleted)
        .fold<DateTime>(lookback, (start, r) =>
            r.completedAt!.isBefore(start) ? r.completedAt! : start);
    final faults = MachineFaultAnalyzer(usageAnalyzer: usageAnalyzer).analyze(
      history, period: MachineUsagePeriod.custom, asOf: now,
      custom: MachineTimeRange(faultStart, now),
    );
    final complete = baseline != null && data.coverage.sum(span) == span.duration;
    final used = complete ? data.usage.sum(span) : null;
    final sessions = complete
        ? (data.sessions.where((s) => !s.start.isBefore(span.start)).toList()
          ..sort((a, b) => a.start.compareTo(b.start))) : null;
    final timeLimit = selected[MaintenanceCriterion.usageTime]?.usageLimit;
    final countLimit = selected[MaintenanceCriterion.usageCount]?.sessionLimit;
    final timeLeft = timeLimit == null || used == null ? null : timeLimit - used;
    final countLeft = countLimit == null || sessions == null
        ? null : countLimit - sessions.length;
    final progress = (
      baseline: baseline,
      used: used,
      sessions: sessions?.length,
      remainingTime: timeLeft?.isNegative == true ? Duration.zero : timeLeft,
      remainingSessions: countLeft != null && countLeft < 0 ? 0 : countLeft,
      timeRatio: timeLimit == null || used == null ? null :
          used.inMicroseconds / timeLimit.inMicroseconds,
      countRatio: countLimit == null || sessions == null ? null :
          sessions.length / countLimit,
    );

    final enoughSample = data.coverage.sum(sample) == sample.duration;
    final sampleUsage = data.usage.sum(sample);
    final sampleCount = data.sessions.where((s) => !s.start.isBefore(sample.start)).length;
    final due = <MaintenanceCriterion, DateTime>{};
    final reasons = <MaintenanceReason>{};
    final days = selected[MaintenanceCriterion.calendar]?.calendarDays;
    if (days != null && baseline != null) {
      due[MaintenanceCriterion.calendar] = _calendarDate(baseline, days);
      reasons.add(MaintenanceReason.calendar);
    }
    if (timeLeft != null && timeLeft <= Duration.zero) {
      var remaining = timeLimit!;
      for (final range in data.usage.within(span)) {
        if (remaining <= range.duration) {
          due[MaintenanceCriterion.usageTime] = range.start.add(remaining);
          break;
        }
        remaining -= range.duration;
      }
    }
    if (countLeft != null && countLeft <= 0) {
      due[MaintenanceCriterion.usageCount] = sessions![countLimit! - 1].start;
    }
    final reached = due.containsKey(MaintenanceCriterion.usageTime) ||
        due.containsKey(MaintenanceCriterion.usageCount);
    if (reached) reasons.add(MaintenanceReason.limitReached);

    final projections = <MaintenanceScenario, MaintenanceProjection>{};
    for (final scenario in MaintenanceScenario.values) {
      final factor = options.factor(scenario);
      DateTime? project(int? left, int amount, {bool duration = false}) {
        if (!enoughSample || left == null || left <= 0 || amount <= 0 ||
            !machine.isActive || running) {
          return null;
        }
        final rate = amount * factor;
        final speed = duration && rate > sample.duration.inMicroseconds
            ? sample.duration.inMicroseconds.toDouble() : rate;
        final micros = left / speed * sample.duration.inMicroseconds;
        if (!micros.isFinite || micros > 8640000000000000000 - now.microsecondsSinceEpoch) {
          return null;
        }
        return now.add(Duration(microseconds: micros.ceil()));
      }

      final time = project(timeLeft?.inMicroseconds, sampleUsage.inMicroseconds,
          duration: true);
      final count = project(countLeft, sampleCount);
      projections[scenario] = (
        timeLimitAt: time, countLimitAt: count, earliest: _earliest([time, count]),
      );
    }
    final estimate = projections[MaintenanceScenario.current]!;
    if (estimate.timeLimitAt != null) {
      due[MaintenanceCriterion.usageTime] = estimate.timeLimitAt!;
    }
    if (estimate.countLimitAt != null) {
      due[MaintenanceCriterion.usageCount] = estimate.countLimitAt!;
    }
    if (due.containsKey(MaintenanceCriterion.usageTime)) {
      reasons.add(MaintenanceReason.usageTime);
    }
    if (due.containsKey(MaintenanceCriterion.usageCount)) {
      reasons.add(MaintenanceReason.usageCount);
    }

    final condition = selected[MaintenanceCriterion.condition];
    if (condition != null && condition.inspectWhen.contains(machine.status)) {
      due[MaintenanceCriterion.condition] = now;
      reasons.add(MaintenanceReason.condition);
    }
    final repeats = selected[MaintenanceCriterion.recurrence]?.repeatLimit;
    final recurring = faults.recurring.any((r) => !r.lastSeen.isBefore(lookback)) ||
        faults.events.any((e) => !e.reportedAt.isBefore(lookback) &&
            e.repeatedAfterMaintenance);
    if (recurring) reasons.add(MaintenanceReason.recurringFault);
    if (repeats != null && faults.recurring.any((r) =>
        r.events.where((e) => !e.reportedAt.isBefore(lookback)).length > repeats)) {
      due[MaintenanceCriterion.recurrence] = now;
      reasons.add(MaintenanceReason.recurrence);
    }

    final open = history.faultRecords.any((e) =>
        !e.reportedAt.isAfter(now) && !e.fault.updatedAt.isAfter(now) &&
        (!e.isResolved || (e.fault.resolvedAt?.isAfter(now) ?? false)));
    if (open) reasons.add(MaintenanceReason.openFault);
    if (machine.isFaulty) reasons.add(MaintenanceReason.faulty);
    if (machine.isUnderMaintenance || running) {
      reasons.add(MaintenanceReason.inMaintenance);
    }
    final previous = MachineTimeRange(
      sample.start.subtract(sample.duration), sample.start,
    );
    final rising = enoughSample && data.coverage.sum(previous) == previous.duration &&
        sampleUsage > data.usage.sum(previous);
    if (rising) reasons.add(MaintenanceReason.risingUsage);
    if (selected.isEmpty) reasons.add(MaintenanceReason.noPolicy);
    if (planned != null) reasons.add(MaintenanceReason.scheduled);
    // A rescheduled or cancelled follow-up supersedes the original reminder.
    final latest = last;
    final superseded = latest != null && records.any((r) =>
        r.id != latest.id && r.type == latest.type &&
        r.scheduledAt.isAfter(latest.completedAt!));
    final followUp = superseded ? null : latest?.nextMaintenanceAt;
    if (followUp != null) reasons.add(MaintenanceReason.nextService);
    final recommendation = _earliest([...due.values, followUp]);
    final earliest = _earliest([planned, recommendation]);
    final overdue = earliest != null && earliest.isBefore(now)
        ? now.difference(earliest) : null;
    final upcoming = earliest != null && overdue == null &&
        earliest.difference(now) <= options.notice;
    if (overdue != null) reasons.add(MaintenanceReason.overdue);
    if (upcoming) reasons.add(MaintenanceReason.upcoming);
    final sufficient = (selected.isNotEmpty || planned != null || followUp != null) &&
        (days == null || baseline != null) &&
        (timeLimit == null || due.containsKey(MaintenanceCriterion.usageTime)) &&
        (countLimit == null || due.containsKey(MaintenanceCriterion.usageCount)) &&
        (repeats == null || !faults.gaps.any((gap) => gap.end.isAfter(lookback)) ||
            due.containsKey(MaintenanceCriterion.recurrence));
    if (!sufficient) reasons.add(MaintenanceReason.insufficientHistory);
    final review = open || reached || due.containsKey(MaintenanceCriterion.condition) ||
        due.containsKey(MaintenanceCriterion.recurrence) ||
        (recurring && repeats == null) || (rising && upcoming);
    final MaintenancePriority priority;
    if (!machine.isActive || running) {
      priority = MaintenancePriority.awaitingIntervention;
    } else if (overdue != null) {
      priority = MaintenancePriority.overdue;
    } else if (review) {
      priority = MaintenancePriority.priorityReview;
    } else if (upcoming) {
      priority = MaintenancePriority.upcoming;
    } else if (!sufficient) {
      priority = MaintenancePriority.insufficientData;
    } else {
      priority = MaintenancePriority.normal;
    }
    return MachineMaintenanceAnalysis(
      machine: machine, asOf: now, faults: faults, records: records,
      usageAfterMaintenance: completed == null ? null : data.analysis,
      progress: progress, policies: selected, projections: projections,
      dueDates: due, nextPlannedAt: planned, recommendedAt: recommendation,
      overdueBy: overdue, priority: priority, sufficientData: sufficient,
      reasons: reasons, gymUtcOffset: usageAnalyzer.gymUtcOffset,
    );
  }

  DateTime? _earliest(Iterable<DateTime?> dates) {
    DateTime? result;
    for (final date in dates) {
      if (date != null && (result == null || date.isBefore(result))) result = date;
    }
    return result;
  }

  DateTime _calendarDate(DateTime start, int days) {
    if (usageAnalyzer.gymUtcOffset != null) {
      return start.toUtc().add(Duration(days: days));
    }
    final d = start.toLocal();
    return DateTime(d.year, d.month, d.day + days, d.hour, d.minute,
        d.second, d.millisecond, d.microsecond).toUtc();
  }
}
