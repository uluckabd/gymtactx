import '../../gym_inventory/widget/gym_machine_status.dart';
import 'machine_risk_assessment.dart';

class GymMachineRiskSummary {
  GymMachineRiskSummary({
    required this.gymId,
    required this.isDemo,
    required this.asOf,
    required Iterable<MachineRiskAssessment> assessments,
  }) : machines = List.unmodifiable(assessments) {
    final ids = <String>{};
    for (final item in machines) {
      if (gymId != item.gymId || isDemo != item.isDemo ||
          !asOf.isAtSameMomentAs(item.asOf) || !ids.add(item.machineId) ||
          item.version != machines.first.version || item.method != machines.first.method) {
        throw ArgumentError('Mixed or duplicate gym assessments.');
      }
    }
  }

  final String gymId;
  final bool isDemo;
  final DateTime asOf;
  final List<MachineRiskAssessment> machines;

  int get total => machines.length;
  late final Map<MachineRiskLevel, int> counts = Map.unmodifiable({
    for (final level in MachineRiskLevel.values)
      level: machines.where((item) => item.score.level == level).length,
  });

  late final List<MachineRiskAssessment> ranked = List.unmodifiable(
    machines.toList()..sort((a, b) {
      final level = b.score.level.index.compareTo(a.score.level.index);
      if (level != 0) return level;
      final score = (b.score.value ?? -1).compareTo(a.score.value ?? -1);
      return score == 0 ? a.machineId.compareTo(b.machineId) : score;
    }),
  );

  late final List<MachineRiskAssessment> currentFaults = List.unmodifiable(
    ranked.where((item) => item.openFault || item.status == GymMachineStatus.faulty),
  );
  late final List<MachineRiskAssessment> technicalReview = List.unmodifiable(
    ranked.where((item) => item.awaitingRelease || item.openFault),
  );
  late final List<MachineRiskAssessment> upcoming = List.unmodifiable(
    ranked.where((item) => item.upcoming),
  );
  late final List<MachineRiskAssessment> overdue = List.unmodifiable(
    ranked.where((item) => item.overdue),
  );
  late final List<MachineRiskAssessment> priority = List.unmodifiable(
    ranked.where((item) => item.awaitingRelease || item.openFault ||
        item.overdue || item.score.level.index >= MachineRiskLevel.high.index)
      .toList()..sort((a, b) {
        int order(MachineRiskAssessment item) =>
            item.awaitingRelease || item.openFault ? 0 : item.overdue ? 1 : 2;
        final group = order(a).compareTo(order(b));
        if (group != 0) return group;
        final score = (b.score.value ?? -1).compareTo(a.score.value ?? -1);
        return score == 0 ? a.machineId.compareTo(b.machineId) : score;
      }),
  );
}
