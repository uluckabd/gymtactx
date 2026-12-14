import '../data/coach_machine_analysis_adapter.dart';
import '../model/coach_assistant_context.dart';
import '../model/coach_machine_evaluation.dart';

final class CoachMachineAnalysisService {
  CoachMachineAnalysisService(this._adapter);

  final CoachMachineAnalysisAdapter _adapter;

  Future<AssistantResult<MachineEvaluation>> machine(String machineId) =>
      _read(() async {
        final item = await _adapter.machine(machineId);
        if (item == null) {
          return AssistantResult<MachineEvaluation>(
            _adapter.scope, AssistantCoverage.unavailable,
            issue: AssistantIssue.unavailable,
          );
        }
        return AssistantResult(
          _adapter.scope, item.coverage,
          data: item,
          updatedAt: item.asOf,
          issue: item.coverage == AssistantCoverage.sufficient
              ? null : AssistantIssue.incomplete,
        );
      });

  Future<AssistantResult<CoachMachineOverview>> overview() => _read(() async {
    final result = await _adapter.overview();
    final empty = result.machines.isEmpty;
    final partial = result.ids(MachineGroup.insufficientData).isNotEmpty;
    return AssistantResult(
      _adapter.scope,
      empty ? AssistantCoverage.missing
          : partial ? AssistantCoverage.partial : AssistantCoverage.sufficient,
      data: result,
      updatedAt: result.period.end,
      issue: empty ? AssistantIssue.missing
          : partial ? AssistantIssue.incomplete : null,
    );
  });

  Future<AssistantResult<T>> _read<T>(
    Future<AssistantResult<T>> Function() read,
  ) async {
    final scope = _adapter.scope;
    scope.check();
    try {
      final result = await read();
      scope.check();
      if (!_adapter.source.controller.active) {
        throw StateError('Inactive machine controller');
      }
      return result;
    } catch (_) {
      scope.check();
      return AssistantResult(scope, AssistantCoverage.failed,
          issue: AssistantIssue.loadFailed);
    }
  }
}
