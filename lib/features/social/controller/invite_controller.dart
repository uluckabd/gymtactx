import 'dart:async';

import 'package:flutter/foundation.dart';

import '../model/gym_invite.dart';
import '../service/invite_service.dart';

class InviteController extends ChangeNotifier {
  InviteController(this.service) {
    service.session.addListener(_clear);
    _subscription = service.changes.listen((_) {
      if (_active) unawaited(refresh());
    }, onError: (Object error) {
      if (!_active) return;
      _reset();
      _error = error;
      notifyListeners();
    });
  }

  final InviteService service;
  late final StreamSubscription<void> _subscription;
  Timer? _expiry;
  int _revision = 0;
  bool _disposed = false, _loading = false;
  Object? _error;
  List<GymInvite> _invites = const [];

  bool get _active => !_disposed && service.current;
  bool get loading => _loading;
  Object? get error => _error;
  List<GymInvite> get invites => _invites;

  Future<void> refresh() async {
    if (!_active) return;
    final revision = ++_revision;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await service.mine();
      if (!_active || revision != _revision) return;
      _invites = result;
      _scheduleExpiry();
    } catch (failure) {
      if (!_active || revision != _revision) return;
      _expiry?.cancel();
      _invites = const [];
      _error = failure;
    } finally {
      if (_active && revision == _revision) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  void _scheduleExpiry() {
    _expiry?.cancel();
    DateTime? next;
    for (final invite in _invites) {
      if (invite.status != InviteStatus.active) continue;
      final approvalEnd = invite.guest?.validUntil;
      final end = approvalEnd != null && approvalEnd.isBefore(invite.expiresAt)
          ? approvalEnd : invite.expiresAt;
      if (next == null || end.isBefore(next)) next = end;
    }
    if (next != null) {
      _expiry = Timer(next.difference(DateTime.now()), () {
        if (!_active) return;
        _scheduleExpiry();
        notifyListeners();
      });
    }
  }

  void _reset() {
    _revision++;
    _expiry?.cancel();
    _loading = false;
    _error = null;
    _invites = const [];
  }

  void _clear() {
    _reset();
    unawaited(_subscription.cancel());
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    service.session.removeListener(_clear);
    _clear();
    super.dispose();
  }
}
