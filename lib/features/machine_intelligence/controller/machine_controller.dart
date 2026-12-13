import 'dart:async';
import 'package:flutter/foundation.dart';
import '../../machine_faults/data/machine_fault_store.dart';
import '../data/machine_history_store.dart';
import '../model/gym_machine_economic_summary.dart';
import '../model/machine_cost_analysis.dart';
import '../model/machine_economic_analysis.dart';
import '../model/machine_history_snapshot.dart';
import '../model/machine_maintenance_policy.dart';
import '../model/machine_risk_assessment.dart';
import '../model/machine_usage_analysis.dart';
import '../service/machine_analysis_service.dart';
import '../service/machine_risk_inputs.dart';
import '../service/machine_risk_projection.dart';

class MachineController extends ChangeNotifier {
  MachineController(this.store, this.faults, DateTime reference,
      {MachineAnalysisService? analysisService})
      : service = analysisService ?? MachineAnalysisService() {
    if (store.gymId != faults.gymId) throw ArgumentError('Mismatched gym.');
    store.inventory.addListener(refresh);
    store.addListener(refresh);
    faults.addListener(refresh);
    _reload(reference);
  }

  final MachineHistoryStore store;
  final MachineFaultStore faults;
  final MachineAnalysisService service;
  final selected = ValueNotifier<String?>(null);
  final _snapshots = <String, MachineHistorySnapshot>{};
  final _items = <String, MachineEconomicAnalysis>{};
  final _usage = <(String, int), MachineUsageAnalysis>{};
  final _inputs = <String, MachineRiskInputs>{};
  final _archive = <String, List<MachineRiskAssessment>>{};
  GymMachineEconomicSummary? summary;
  bool failed = false;
  bool _closed = false;
  bool _queued = false;
  int _generation = 0;
  bool get active => !_closed && store.isCurrent();

  // Routes above CoachMainPage may still be mounted during a scope change.
  // Invalidate them after the current build, before releasing listeners.
  void close() {
    if (_closed) return;
    _closed = true;
    scheduleMicrotask(() {
      notifyListeners();
      dispose();
    });
  }

  MachineEconomicAnalysis? find(String id) => active ? _items[id] : null;

  MachineHistorySnapshot history(String id) {
    if (!active || !_snapshots.containsKey(id)) throw StateError('Inactive scope');
    return _snapshots[id]!;
  }

  void refresh() {
    if (_closed || _queued) return;
    _queued = true;
    _generation++;
    scheduleMicrotask(() {
      _queued = false;
      if (active) _reload(DateTime.now());
    });
  }

  Future<void> _reload(DateTime reference) async {
    if (!active) return;
    final generation = ++_generation;
    final next = <String, MachineHistorySnapshot>{};
    final inputs = <String, MachineRiskInputs>{};
    _items.clear();
    summary = null;
    failed = false;
    _usage.clear();
    _inputs.clear();
    _snapshots.clear();
    notifyListeners();
    try {
      final options = <String, MachineAnalysisOptions>{};
      for (final machine in store.inventory.machines) {
        final id = machine.id;
        options[id] = MachineAnalysisOptions(
          onSnapshot: (snapshot) => next[id] = snapshot,
          onInputs: (input) => inputs[id] = input,
          archive: _archive[id] ?? const [],
          policies: [
            if (store.isDemo)
              MachineMaintenancePolicy(
                gymId: store.gymId, machineId: id, isDemo: true,
                source: MaintenancePolicySource.demo,
                usageLimit: const Duration(hours: 200),
              ),
          ],
          profile: store.isDemo ? MachineEconomicProfile(
            gymId: store.gymId, machineId: id, isDemo: true,
            machineType: machine.name.trim().toLowerCase(),
          ) : null,
        );
      }
      final result = await service.summarize(
        store: store, asOf: reference, options: options,
      );
      if (!active || generation != _generation) return;
      _snapshots.addAll(next);
      _inputs.addAll(inputs);
      summary = result;
      _archive.removeWhere((id, _) => !next.containsKey(id));
      for (final item in result.machines) {
        _items[item.machineId] = item;
        final list = _archive[item.machineId] ??= [];
        final day = item.risk.asOf.toLocal();
        list.removeWhere((old) {
          final date = old.asOf.toLocal();
          return day.difference(date).inDays > 30 ||
              (date.year == day.year && date.month == day.month && date.day == day.day);
        });
        list.add(item.risk);
      }
      if (!next.containsKey(selected.value)) {
        selected.value = (result.machines.where((m) =>
            !m.risk.awaitingRelease && m.risk.score.value != null).firstOrNull ??
            result.machines.firstOrNull)?.machineId;
      }
    } catch (_) {
      if (!active || generation != _generation) return;
      failed = true;
    }
    notifyListeners();
  }

  MachineUsageAnalysis usage(MachineEconomicAnalysis item, int days) {
    if (!identical(find(item.machineId), item)) throw StateError('Stale analysis.');
    if (days == 90) return item.usage;
    return _usage.putIfAbsent((item.machineId, days), () {
      final end = item.risk.asOf;
      return service.engine.planner.usageAnalyzer.analyze(
        history(item.machineId), period: MachineUsagePeriod.custom, asOf: end,
        custom: MachineTimeRange(end.subtract(Duration(days: days)), end),
      );
    });
  }

  MachineRiskForecast simulate(MachineEconomicAnalysis item, int percent,
      DateTime serviceAt, int delay) {
    final engine = service.engine;
    if (!identical(find(item.machineId), item)) throw StateError('Stale analysis.');
    final inputs = _inputs[item.machineId]!;
    final projection = MachineRiskProjection(engine.scorer);
    return MachineRiskForecast(
      assessment: item.risk, history: item.forecast.history,
      series: {
        for (final scenario in [RiskScenario.current, RiskScenario.maintenanceDone,
            RiskScenario.maintenanceDelayed])
          scenario: projection.project(
            inputs, item.risk, scenario, RiskPeriod.days30, null,
            usageMultiplier: percent / 100,
            assumedService: serviceAt, assumedDelay: Duration(days: delay),
          ),
      },
    );
  }

  @override
  void dispose() {
    _closed = true;
    _generation++;
    store.inventory.removeListener(refresh);
    store.removeListener(refresh);
    faults.removeListener(refresh);
    summary = null;
    _archive.clear();
    _items.clear();
    _usage.clear();
    _inputs.clear();
    _snapshots.clear();
    selected.dispose();
    super.dispose();
  }
}
