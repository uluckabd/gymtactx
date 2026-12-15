import 'dart:async';
import 'package:flutter/foundation.dart';

import '../../achievements/model/achievement.dart';
import '../../auth/session/app_session.dart';
import '../data/story_sources.dart';
import '../model/gym_battle.dart';
import '../service/battle_service.dart';

class BattleController extends ChangeNotifier implements BattleStorySource {
  BattleController(this.service) {
    service.session.addListener(_clear);
    _subscription = service.changes.listen((_) {
      if (_active) unawaited(refresh());
    }, onError: (Object error) {
      if (!_active) return;
      _revision++;
      _overview = null;
      _loading = false;
      _error = error;
      notifyListeners();
    });
  }

  final BattleService service;
  late final StreamSubscription<void> _subscription;
  BattleOverview? _overview;
  Object? _error;
  bool _disposed = false, _loading = false;
  int _revision = 0;

  bool get _active => !_disposed && service.current;
  Object? get error => _error;
  bool get loading => _loading;
  List<GymBattle> get battles => _overview?.battles ?? const [];
  Iterable<GymBattle> get active =>
      battles.where((e) => e.status == BattleStatus.active);
  Iterable<GymBattle> get completed =>
      battles.where((e) => e.status == BattleStatus.completed);
  @override
  List<Achievement> get battleAwards => _overview?.achievements ?? const [];
  @override
  AppSession get battleSession => service.session;
  @override
  CompletedSocialResult? wonChallenge(String id) =>
      _active ? service.wonChallenge(id) : null;

  Future<void> refresh() async {
    if (!_active) return;
    final revision = ++_revision;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      final result = await service.overview();
      if (_active && revision == _revision) _overview = result;
    } catch (error) {
      if (!_active || revision != _revision) return;
      _overview = null;
      _error = error;
    } finally {
      if (_active && revision == _revision) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  Future<String> create(BattlePlan plan, Set<String> guests,
      {int? personalTarget, bool shareContribution = false}) async {
    if (!_active) throw StateError('Inactive battle controller');
    final id = await service.create(plan, guests, personalTarget: personalTarget,
        shareContribution: shareContribution);
    if (!_active) throw StateError('Expired battle session');
    return id;
  }

  Future<void> act(GymBattle battle, BattleAction action,
      {int? personalTarget, bool shareContribution = false}) {
    if (!_active) throw StateError('Inactive battle controller');
    return service.act(battle, action, personalTarget: personalTarget,
        shareContribution: shareContribution);
  }

  void _clear() {
    _revision++;
    _overview = null;
    _error = null;
    _loading = false;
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
