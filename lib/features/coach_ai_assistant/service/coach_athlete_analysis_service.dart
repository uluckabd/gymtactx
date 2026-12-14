import '../data/coach_athlete_analysis_adapter.dart';
import '../model/coach_assistant_context.dart';
import '../model/coach_athlete_evaluation.dart';

typedef _CacheEntry = ({
  DateTime created,
  Future<CoachAthleteEvaluation> value,
});

final class CoachAthleteAnalysisService {
  CoachAthleteAnalysisService(this._adapter);

  final CoachAthleteAnalysisAdapter _adapter;
  final _cache = <(String, AthleteWindow), _CacheEntry>{};
  CoachAssistantScope get _scope => _adapter.scope;
  bool _listening = false;
  bool _disposed = false;

  /// Called by a membership/history source when it publishes a revision.
  void invalidateMember(String memberId) {
    _check();
    _cache.removeWhere((key, _) => key.$1 == memberId);
  }

  Set<String> assignedIds(CoachAssistantScope scope) {
    _check();
    if (!identical(scope, _scope)) throw StateError('Mixed athlete scope');
    return _adapter.assignedIds;
  }

  void dispose() {
    _disposed = true;
    _cache.clear();
    if (_listening) {
      _adapter.source.repository.session.removeListener(dispose);
      _listening = false;
    }
  }

  void _check() {
    _scope.check();
    if (_disposed) throw StateError('Closed athlete analysis');
  }

  Future<AssistantResult<CoachAthleteEvaluation>> member(
    String memberId, {
    AthleteWindow window = AthleteWindow.month,
  }) async {
    _check();
    if (!_adapter.assignedIds.contains(memberId)) {
      invalidateMember(memberId);
      return AssistantResult(_scope, AssistantCoverage.unavailable,
          issue: AssistantIssue.accessDenied);
    }
    if (!_listening) {
      _adapter.source.repository.session.addListener(dispose);
      _listening = true;
    }
    final now = DateTime.now();
    _cache.removeWhere((_, entry) =>
        now.difference(entry.created) >= const Duration(minutes: 5) ||
        entry.created.day != now.day);
    final key = (memberId, window);
    final entry = _cache.putIfAbsent(key, () => (
      created: now,
      value: _adapter.evaluate(memberId, window),
    ));
    try {
      final analysis = await entry.value;
      _check();
      if (_cache[key]?.value != entry.value || !_adapter.assignedIds.contains(memberId) ||
          analysis.memberId != memberId || !identical(analysis.scope, _scope)) {
        throw StateError('Invalid athlete scope');
      }
      return AssistantResult(_scope, analysis.coverage,
          data: analysis, updatedAt: analysis.analyzedAt,
          issue: analysis.coverage == AssistantCoverage.sufficient
              ? null
              : analysis.coverage == AssistantCoverage.missing
                  ? AssistantIssue.missing : AssistantIssue.incomplete);
    } catch (_) {
      _check();
      if (_cache[key]?.value == entry.value) _cache.remove(key);
      return AssistantResult(_scope, AssistantCoverage.failed,
          issue: AssistantIssue.loadFailed);
    }
  }

  Future<AssistantResult<CoachAthleteRoster>> roster({
    AthleteWindow window = AthleteWindow.month,
  }) async {
    _check();
    final ids = _adapter.assignedIds;
    final groups = <AthleteGroup, Set<String>>{};
    final failed = <String>{};
    DateTime? oldest;
    var partial = false;
    // Keep only one temporary history open at a time.
    for (final id in ids) {
      final result = await member(id, window: window);
      _check();
      final analysis = result.data;
      if (analysis == null) {
        failed.add(id);
        continue;
      }
      if (oldest == null || analysis.analyzedAt.isBefore(oldest)) {
        oldest = analysis.analyzedAt;
      }
      partial |= result.coverage != AssistantCoverage.sufficient;
      for (final group in analysis.groups) {
        (groups[group] ??= {}).add(id);
      }
    }
    _check();
    final coverage = ids.isEmpty ? AssistantCoverage.missing
        : failed.length == ids.length ? AssistantCoverage.failed
        : partial || failed.isNotEmpty ? AssistantCoverage.partial
        : AssistantCoverage.sufficient;
    return AssistantResult(_scope, coverage,
        data: CoachAthleteRoster(window, groups, failed),
        updatedAt: oldest,
        issue: failed.isNotEmpty ? AssistantIssue.loadFailed
            : ids.isEmpty ? AssistantIssue.missing
            : partial ? AssistantIssue.incomplete : null);
  }
}
