import 'dart:async';

import '../model/machine_risk_assessment.dart';
import 'machine_risk_inputs.dart';

enum PredictionFailure { accessDenied, unavailable, invalidResponse }

class MachinePredictionException implements Exception {
  const MachinePredictionException(this.reason);
  final PredictionFailure reason;

  @override
  String toString() => 'MachinePredictionException(${reason.name})';
}

/// Internal input. External adapters must explicitly select non-personal
/// features; never serialize the entire maintenance plan or notes.
class MachinePredictionRequest {
  MachinePredictionRequest({
    required this.inputs,
    required this.period,
    this.machineType,
    this.authorizedReleaseAt,
    Iterable<MachineRiskAssessment> archive = const [],
  }) : archive = List.unmodifiable(archive.where((a) =>
      !a.asOf.isAfter(inputs.plan.asOf))) {
    for (final item in this.archive) {
      if (item.gymId != gymId || item.machineId != machineId || item.isDemo != isDemo) {
        throw ArgumentError('Mismatched assessment archive.');
      }
    }
    if (authorizedReleaseAt?.isBefore(asOf) ?? false) {
      throw ArgumentError('Invalid release date.');
    }
  }

  final MachineRiskInputs inputs;
  final RiskPeriod period;
  final String? machineType;
  final DateTime? authorizedReleaseAt;
  final List<MachineRiskAssessment> archive;
  String get machineId => inputs.plan.machine.id;
  String get gymId => inputs.plan.machine.gymId;
  bool get isDemo => inputs.plan.faults.usage.isDemo;
  DateTime get asOf => inputs.plan.asOf;

  void validate(MachineRiskForecast result) {
    const invalid = MachinePredictionException(PredictionFailure.invalidResponse);
    final a = result.assessment;
    if (a.machineId != machineId || a.gymId != gymId || a.isDemo != isDemo ||
        a.asOf != asOf || a.status != inputs.plan.machine.status ||
        a.awaitingRelease != inputs.blocked || a.version.trim().isEmpty ||
        result.series.length != RiskScenario.values.length ||
        result.history.length != period.days) {
      throw invalid;
    }
    DateTime? prior;
    for (final p in result.history) {
      if (p.kind != RiskPointKind.historical || !p.date.isBefore(asOf) ||
          (prior != null && !p.date.isAfter(prior))) {
        throw invalid;
      }
      prior = p.date;
    }
    for (final entry in result.series.entries) {
      if (entry.value.length != period.days) throw invalid;
      for (var i = 0; i < entry.value.length; i++) {
        final p = entry.value[i];
        if (p.kind != RiskPointKind.projected || p.scenario != entry.key ||
            p.date != asOf.add(Duration(days: i + 1)) ||
            (inputs.blocked && !(authorizedReleaseAt?.isBefore(p.date) ?? false) &&
                (p.expectedUsage != null || p.score?.value != null))) {
          throw invalid;
        }
      }
    }
  }
}

abstract interface class MachinePredictionProvider {
  FutureOr<MachineRiskForecast> predict(MachinePredictionRequest request);
}
