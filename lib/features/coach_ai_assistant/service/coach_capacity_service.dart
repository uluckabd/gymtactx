import '../../home/model/gym_occupancy.dart';
import '../data/coach_capacity_adapter.dart';
import '../model/coach_assistant_context.dart';
import '../model/coach_capacity_analysis.dart';

final class CoachCapacityService {
  CoachCapacityService(this._adapter);

  final CoachCapacityAdapter _adapter;
  Future<AssistantResult<CoachCapacityAnalysis>>? _pending;

  Future<AssistantResult<CoachCapacityAnalysis>> analyze() {
    _adapter.scope.check();
    return _pending ??= _load().whenComplete(() => _pending = null);
  }

  Future<AssistantResult<CoachCapacityAnalysis>> _load() async {
    final scope = _adapter.scope;
    final reference = DateTime.now();
    try {
      final data = await _adapter.load(reference);
      scope.check();
      if (!_adapter.active) throw StateError('Inactive inventory');
      final week = <int, WeekdayCapacityForecast>{};
      for (final day in data.week) {
        final points = <CapacityForecastPoint>[];
        for (final hour in day.hourlyForecasts) {
          if (hour.hour < 0 || hour.hour > 23 ||
              !hour.occupancyPercentage.isFinite ||
              hour.occupancyPercentage < 0 || hour.occupancyPercentage > 100) {
            continue;
          }
          final groups = <String, double>{};
          for (final entry in data.projections.entries) {
            final percent = entry.value.getPercentage(
              weekday: day.weekday,
              hour: hour.formattedHour,
            );
            if (percent != null && percent >= 0 && percent <= 100) {
              groups[entry.key] = percent;
            }
          }
          points.add(CapacityForecastPoint(
              hour.hour, hour.occupancyPercentage, hour.level, groups));
        }
        if (points.isNotEmpty) {
          week[day.weekday] = WeekdayCapacityForecast(
              day.weekday, day.generatedAt, points);
        }
      }

      final result = CoachCapacityAnalysis(
        scope: scope,
        reference: reference,
        current: data.current,
        equipment: data.equipment,
        week: Map.unmodifiable(week),
        upcoming: List.unmodifiable(_slots(reference, week, data.equipment)),
        faultyMachineIds: data.faulty,
        maintenanceMachineIds: data.maintenance,
        machineForecastBuiltAt: data.builtAt,
      );
      final partial = data.current?.ratio == null || data.equipment.isEmpty ||
          week.length < 7 || data.projections.isEmpty;
      return AssistantResult(
        scope,
        partial ? AssistantCoverage.partial : AssistantCoverage.sufficient,
        data: result,
        updatedAt: data.current?.updatedAt,
        issue: data.current == null ? AssistantIssue.loadFailed
            : partial ? AssistantIssue.incomplete : null,
      );
    } catch (_) {
      scope.check();
      return AssistantResult(scope, AssistantCoverage.failed,
          issue: AssistantIssue.loadFailed);
    }
  }

  // Only sampled times, with no interpolation or assumed queue duration.
  Iterable<CapacitySlot> _slots(
    DateTime reference,
    Map<int, WeekdayCapacityForecast> week,
    Map<String, EquipmentCapacity> equipment,
  ) sync* {
    for (var offset = 0; offset < 7; offset++) {
      final date = DateTime(reference.year, reference.month, reference.day + offset);
      final day = week[date.weekday];
      if (day == null) continue;
      for (final point in day.points) {
        final at = DateTime(date.year, date.month, date.day, point.hour);
        if (!at.isAfter(reference) || at.hour != point.hour) continue;
        final busy = point.level == GymOccupancyLevel.high;
        final constrained = <String>{};
        final reduced = <String>{};
        final routine = <String>{};
        for (final entry in equipment.entries) {
          final id = entry.key;
          final usage = entry.value.usage;
          final percent = point.equipmentPercent[id];
          final level = percent == null ? null :
              GymOccupancyLevelExtension.fromRatio(percent / 100);
          // Conditional on the present outages continuing, not an outage forecast.
          if (usage.unavailableCount > 0 && busy) reduced.add(id);
          if (level == GymOccupancyLevel.high || reduced.contains(id)) {
            constrained.add(id);
          }
          if (point.level == GymOccupancyLevel.low &&
              level == GymOccupancyLevel.low && usage.unavailableCount == 0) {
            routine.add(id);
          }
        }
        yield (
          at: at,
          forecast: point,
          constrainedGroups: Set<String>.unmodifiable(constrained),
          reducedCapacityGroups: Set<String>.unmodifiable(reduced),
          routineMaintenanceGroups: Set<String>.unmodifiable(routine),
        );
      }
    }
  }
}
