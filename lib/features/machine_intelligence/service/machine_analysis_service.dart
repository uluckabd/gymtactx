import '../model/machine_history_snapshot.dart';
import '../../gym_inventory/model/gym_machine.dart';
import '../data/machine_history_store.dart';
import '../model/gym_machine_economic_summary.dart';
import '../model/machine_cost_analysis.dart';
import '../model/machine_economic_analysis.dart';
import '../model/machine_maintenance_policy.dart';
import '../model/machine_risk_assessment.dart';
import '../model/machine_usage_analysis.dart';
import 'machine_cost_analyzer.dart';
import 'machine_cost_projector.dart';
import 'machine_efficiency_analyzer.dart';
import 'machine_fault_analyzer.dart';
import 'machine_risk_engine.dart';
import 'machine_prediction_provider.dart';
import 'machine_risk_inputs.dart';

class MachineAnalysisOptions {
  MachineAnalysisOptions({
    this.profile,
    this.onSnapshot,
    this.onInputs,
    this.schedule,
    this.authorizedReleaseAt,
    Iterable<MachineMaintenancePolicy> policies = const [],
    Iterable<MachineRiskAssessment> archive = const [],
  }) : policies = List.unmodifiable(policies),
       archive = List.unmodifiable(archive);

  final MachineEconomicProfile? profile;
  final void Function(MachineHistorySnapshot)? onSnapshot;
  final void Function(MachineRiskInputs)? onInputs;
  final MachineCapacitySchedule? schedule;
  final DateTime? authorizedReleaseAt;
  final List<MachineMaintenancePolicy> policies;
  final List<MachineRiskAssessment> archive;
}

class MachineAnalysisService {
  MachineAnalysisService({RuleBasedMachineRiskEngine? engine, this.provider})
      : engine = engine ?? RuleBasedMachineRiskEngine();

  final RuleBasedMachineRiskEngine engine;
  final MachinePredictionProvider? provider;
  late final MachineEfficiencyAnalyzer _efficiency = MachineEfficiencyAnalyzer(
    MachineCostAnalyzer(MachineCostProjector(engine.scorer.config)),
  );
  late final MachineFaultAnalyzer _faults = MachineFaultAnalyzer(
    usageAnalyzer: engine.planner.usageAnalyzer,
  );

  Future<MachineEconomicAnalysis> analyze({
    required MachineHistoryStore store,
    required String machineId,
    required DateTime asOf,
    Duration lookback = const Duration(days: 90),
    RiskPeriod forecastPeriod = RiskPeriod.days30,
    MachineAnalysisOptions? options,
  }) async {
    final machine = store.inventory.getMachine(machineId);
    if (!store.isCurrent() || machine == null) {
      throw StateError('Inactive machine scope.');
    }
    return _load(store, machine, _window(asOf, lookback), forecastPeriod, options);
  }

  Future<GymMachineEconomicSummary> summarize({
    required MachineHistoryStore store,
    required DateTime asOf,
    Duration lookback = const Duration(days: 90),
    RiskPeriod forecastPeriod = RiskPeriod.days30,
    Map<String, MachineAnalysisOptions> options = const {},
  }) async {
    final period = _window(asOf, lookback);
    if (!store.isCurrent()) throw StateError('Inactive machine session.');
    final inventory = store.inventory.machines;
    final settings = Map<String, MachineAnalysisOptions>.of(options);
    if (settings.keys.any((id) => store.inventory.getMachine(id) == null)) {
      throw ArgumentError('Unknown inventory identifier.');
    }
    final analyses = <MachineEconomicAnalysis>[];
    for (final machine in inventory) {
      analyses.add(await _load(store, machine, period, forecastPeriod, settings[machine.id]));
      if (!store.isCurrent() || !identical(inventory, store.inventory.machines)) {
        throw StateError('Inventory or session changed.');
      }
    }
    return GymMachineEconomicSummary(
      gymId: store.gymId, isDemo: store.isDemo, period: period, analyses: analyses,
    );
  }

  MachineTimeRange _window(DateTime asOf, Duration lookback) {
    if (lookback <= Duration.zero) throw ArgumentError.value(lookback);
    return MachineTimeRange(asOf.subtract(lookback), asOf);
  }

  Future<MachineEconomicAnalysis> _load(
    MachineHistoryStore store,
    GymMachine machine,
    MachineTimeRange window,
    RiskPeriod period,
    MachineAnalysisOptions? options,
  ) async {
    final history = await store.loadHistory(
      gymId: store.gymId, machineId: machine.id, isDemo: store.isDemo,
    );
    if (!store.isCurrent() || !identical(machine, store.inventory.getMachine(machine.id))) {
      throw StateError('Machine or session changed.');
    }
    final profile = options?.profile;
    if (profile != null && (profile.gymId != store.gymId ||
        profile.machineId != machine.id || profile.isDemo != store.isDemo)) {
      throw ArgumentError('Mismatched machine profile.');
    }
    final inputs = engine.prepare(machine, history, window.end, options?.policies ?? const []);
    final request = MachinePredictionRequest(
      inputs: inputs, period: period, machineType: profile?.machineType,
      archive: options?.archive ?? const [],
      authorizedReleaseAt: options?.authorizedReleaseAt,
    );
    final forecast = await (provider ?? engine).predict(request);
    if (!store.isCurrent() || !identical(machine, store.inventory.getMachine(machine.id))) {
      throw const MachinePredictionException(PredictionFailure.accessDenied);
    }
    request.validate(forecast);
    options?.onSnapshot?.call(history);
    options?.onInputs?.call(inputs);
    final existing = inputs.plan.faults;
    final range = existing.usage.current.range;
    final faults = range.start == window.start && range.end == window.end &&
        options?.schedule == null ? existing : _faults.analyze(
      history, period: MachineUsagePeriod.custom, asOf: window.end,
      custom: window, schedule: options?.schedule,
    );
    return _efficiency.analyze(
      maintenance: inputs.plan, faults: faults,
      forecast: forecast, profile: profile,
    );
  }
}
