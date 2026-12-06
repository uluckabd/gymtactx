import 'dart:async';

enum SaveResult { saved, busy, failed, stale }

/// Serializes a form's writes and publishes local state only after persistence.
class SaveOperation<T> {
  bool _pending = false;

  Future<SaveResult> run(
    T draft, {
    FutureOr<void> Function(T)? persist,
    required bool Function() isCurrent,
    required void Function(T) commit,
  }) async {
    if (!isCurrent()) return SaveResult.stale;
    if (_pending) return SaveResult.busy;
    _pending = true;
    try {
      try {
        if (persist != null) await persist(draft);
      } catch (_) {
        return isCurrent() ? SaveResult.failed : SaveResult.stale;
      }
      if (!isCurrent()) return SaveResult.stale;
      commit(draft);
      return SaveResult.saved;
    } finally {
      _pending = false;
    }
  }
}
