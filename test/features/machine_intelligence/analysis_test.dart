import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_fault_history_entry.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_usage_analysis.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_maintenance_analysis.dart';
import 'package:gymtactx/features/machine_intelligence/model/machine_maintenance_policy.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_fault_classifier.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_fault_analyzer.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_usage_analyzer.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_maintenance_calendar.dart';
import 'package:gymtactx/features/machine_intelligence/service/machine_maintenance_planner.dart';
import 'fixtures.dart';

void main() {
  const usage = MachineUsageAnalyzer(gymUtcOffset: Duration.zero);
  const faults = MachineFaultAnalyzer(usageAnalyzer: usage);
  final window = MachineTimeRange(ago(30), now);
  final planner = MachineMaintenancePlanner(usageAnalyzer: usage);

  test('midnight, overlapping and duplicate sessions split by month and hour', () {
    final start = DateTime.utc(2026, 2, 28, 23);
    final data = usage.analyze(snapshot(uses: [
      use(1, start: start, hours: 2), use(1, start: start, hours: 2),
      use(2, start: start.add(const Duration(hours: 1)), hours: 2),
      use(-1, hours: 5),
    ]), period: MachineUsagePeriod.custom,
        custom: MachineTimeRange(DateTime.utc(2026, 2, 28), DateTime.utc(2026, 3, 2)),
        asOf: now);
    expect(data.totalUsage, const Duration(hours: 3));
    expect(data.averageSession, const Duration(minutes: 90));
    expect(data.sessionCount, 2);
    expect(data.ignoredRecords, 1);
    expect(data.overlappingRecords, 1);
    expect(data.daily.map((p) => p.usage!.inHours), [1, 2]);
    expect(data.monthly.map((p) => p.usage!.inHours), [1, 2]);
    expect(data.weekly.single.usage, data.totalUsage);
    expect(data.hourly[23], const Duration(hours: 1));
    expect(data.hourly[0], const Duration(hours: 1));
    expect(data.weekdays[6], const Duration(hours: 2));
    expect(data.daily.clear, throwsUnsupportedError);
  });

  test('half-open boundaries, local offset, previous period and capacity', () {
    final data = const MachineUsageAnalyzer(gymUtcOffset: Duration(hours: 3)).analyze(
      snapshot(uses: [use(31), use(30, hours: 2), use(2, hours: 4), use(0)],
        services: [service(5)], statuses: [change(4, active, broken), change(1, broken, active)]),
      period: MachineUsagePeriod.custom, custom: window, asOf: now,
      schedule: MachineCapacitySchedule(gymId: gym, machineId: 'm', isDemo: true,
          period: window, openings: [window, window], initialStatus: active),
    );
    expect(data.totalUsage, const Duration(hours: 6));
    expect(data.usageSinceMaintenance, const Duration(hours: 4));
    expect(data.comparison.percentChange, 500);
    expect(data.hourly[3], const Duration(hours: 2));
    expect(data.availableCapacity, const Duration(days: 27));
    expect(data.utilization, closeTo(2 / (27 * 24), 1e-9));
  });

  test('unknown, monitored zero, partial history and zero denominator differ', () {
    MachineUsageAnalysis result(int days) => usage.analyze(snapshot(days: days),
        period: MachineUsagePeriod.custom, custom: window, asOf: now);
    expect(result(0).totalUsage, isNull);
    expect(result(0).sessionCount, isNull);
    expect(result(5).current.coverage, MachineUsageCoverage.partial);
    expect(result(5).dailyAverage, isNull);
    expect(result(90).totalUsage, Duration.zero);
    expect(result(90).sessionCount, 0);
    expect(result(90).comparison.percentChange, isNull);
    expect(result(90).utilization, isNull);
  });

  test('large history merges contiguous sessions without fabricating overlaps', () {
    final data = usage.analyze(snapshot(uses: [
      for (var i = 1; i <= 5000; i++)
        use(i, start: now.subtract(Duration(hours: i))),
    ]), period: MachineUsagePeriod.custom, custom: window, asOf: now);
    expect(data.sessionCount, 720);
    expect(data.totalUsage, window.duration);
    expect(data.overlappingRecords, 0);
  });

  test('Turkish normalization, uncertainty and structured precedence', () {
    const classifier = MachineFaultClassifier();
    expect(classifier.classify(fault(1, text: 'AĞIRLIK sıkışıyor!')),
        MachineFaultCategory.weightMechanism);
    for (final text in ['Çalışmıyor', 'Motor ve kablo', '...']) {
      expect(classifier.classify(fault(1, text: text)), MachineFaultCategory.unknown);
    }
    expect(classifier.classify(MachineFaultHistoryEntry(fault: fault(1).fault,
        isDemo: true, category: MachineFaultCategory.electrical)), MachineFaultCategory.electrical);
  });

  test('resolution, real repairs, operating hours and physical downtime are distinct', () {
    final result = faults.analyze(snapshot(
      faults: [fault(20, resolved: false), fault(20, confirmed: true),
          fault(10, confirmed: true), fault(1, resolved: false), fault(-1)],
      uses: [use(15, hours: 3), use(14, hours: 2)],
      services: [service(16)],
      statuses: [change(20, active, broken), change(19, broken, repair),
          change(17, repair, active), change(1, active, broken)],
    ), period: MachineUsagePeriod.custom, custom: window, asOf: now);
    expect(result.total, 3);
    expect(result.open, 1);
    expect(result.resolved, 2);
    expect(result.recurring.single.repeatCount, 2);
    expect(result.events[1].repeatedAfterMaintenance, isTrue);
    expect(result.events[1].usageAfterMaintenance, const Duration(hours: 5));
    expect(result.reliability.meanReportInterval, const Duration(hours: 228));
    expect(result.reliability.meanResolution, const Duration(hours: 6));
    expect(result.reliability.mtbf, const Duration(hours: 5));
    expect(result.reliability.mttr, const Duration(hours: 4));
    expect(result.downtime.episodes, hasLength(2));
    expect(result.downtime.total, const Duration(days: 4));
    expect(result.downtime.ongoing, const Duration(days: 1));
    expect(result.downtime.maintenance, const Duration(days: 2));
    expect(result.downtime.availability, closeTo(26 / 30, 1e-9));
  });

  test('unconfirmed faults cannot produce repair or operating metrics', () {
    final result = faults.analyze(snapshot(days: 0, faults: [fault(5), fault(3)]),
        period: MachineUsagePeriod.custom, custom: window, asOf: now);
    expect(result.reliability.mtbf, isNull);
    expect(result.reliability.mttr, isNull);
    expect(result.downtime.availability, isNull);
    expect(result.frequency.previous, isNull);
  });

  MachineMaintenancePolicy policy({int? days, int? hours, int? count,
      MaintenancePolicySource source = MaintenancePolicySource.demo}) =>
      MachineMaintenancePolicy(gymId: gym, machineId: 'm', isDemo: true,
          source: source, calendarDays: days, sessionLimit: count,
          usageLimit: hours == null ? null : Duration(hours: hours));

  test('manufacturer overrides calendar only, earliest usage criterion wins', () {
    final plan = planner.analyze(machine(), snapshot(
      uses: [for (var i = 1; i <= 60; i++) use(i, hours: 2)],
      services: [service(10)],
    ), asOf: now, policies: [policy(days: 30, hours: 30, count: 12),
        policy(days: 18, source: MaintenancePolicySource.manufacturer)]);
    expect(plan.progress.used, const Duration(hours: 20));
    expect(plan.progress.remainingSessions, 2);
    expect(plan.progress.remainingTime, const Duration(hours: 10));
    expect(plan.dueDates[MaintenanceCriterion.calendar], ago(-8));
    expect(plan.dueDates[MaintenanceCriterion.usageTime], ago(-5));
    expect(plan.recommendedAt, ago(-2));
    expect(plan.priority, MaintenancePriority.upcoming);
    const calendar = MachineMaintenanceCalendar();
    expect(calendar.entries([plan]), hasLength(2));
    expect(calendar.entries([plan], period: MaintenanceCalendarPeriod.next7Days), hasLength(1));
  });

  test('no invented dates, overdue threshold and cancelled records', () {
    expect(planner.analyze(machine(), snapshot(), asOf: now).recommendedAt, isNull);
    expect(planner.analyze(machine(), snapshot(days: 0), asOf: now,
        policies: [policy(hours: 10)]).recommendedAt, isNull);
    final plan = planner.analyze(machine(), snapshot(services: [
      service(20, parts: ['Kayış']), service(2, planned: true),
    ]), asOf: now, policies: [policy(days: 15)]);
    expect(plan.overdueCount, 1);
    expect(plan.overdueBy, const Duration(days: 5));
    expect(plan.priority, MaintenancePriority.overdue);
    expect(plan.parts.single.part, 'Kayış');
  });
}
