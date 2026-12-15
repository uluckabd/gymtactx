import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../explore/core/search_debounce.dart';
import '../model/social_models.dart';
import '../service/social_service.dart';

enum SocialState { idle, loading, success, empty, error }

/// Create one controller per authenticated session.
class SocialController extends ChangeNotifier {
  SocialController(this.service) {
    service.session.addListener(_clear);
    _subscription = service.changes.listen((_) {
      if (!_active) return;
      if (_query.isNotEmpty) search(_query);
      _suggestions = const [];
      _suggestionRevision++;
      unawaited(refresh());
    }, onError: (Object _) {
      _clearData();
      _error = SocialFailure.unavailable;
      notifyListeners();
    });
  }

  final SocialService service;
  final _debounce = SearchDebounce();
  late final StreamSubscription<void> _subscription;
  int _revision = 0, _searchRevision = 0, _suggestionRevision = 0;
  bool _disposed = false;
  SocialOverview? _data;
  SocialFailure? _error;
  bool _loading = false;
  String _query = '';
  List<SocialProfile> _results = const [];
  List<FriendSuggestion> _suggestions = const [];
  SocialState _searchState = SocialState.idle;

  bool get _active => !_disposed && service.current;
  SocialOverview? get data => _data;
  SocialFailure? get error => _error;
  bool get loading => _loading;
  List<SocialProfile> get results => _results;
  List<FriendSuggestion> get suggestions => _suggestions;
  SocialState get searchState => _searchState;
  SocialState get state {
    if (_loading) return SocialState.loading;
    if (_error != null) return SocialState.error;
    final value = _data;
    if (value == null) return SocialState.idle;
    return value.relationships.isEmpty && value.activities.isEmpty &&
            value.blocked.isEmpty && value.notices.isEmpty
        ? SocialState.empty : SocialState.success;
  }

  Iterable<Friendship> get _links => _data?.relationships ?? const [];
  Iterable<Friendship> get friends =>
      _links.where((r) => r.status == FriendshipStatus.accepted);
  Iterable<Friendship> get incoming => _links.where((r) =>
      r.status == FriendshipStatus.pending && r.recipient == _data?.me.userId);
  Iterable<Friendship> get outgoing => _links.where((r) =>
      r.status == FriendshipStatus.pending && r.sender == _data?.me.userId);

  void search(String query) {
    if (!_active) return;
    _debounce.cancel();
    final revision = ++_searchRevision;
    _query = query.trim();
    _results = const [];
    _searchState = _query.isEmpty ? SocialState.idle : SocialState.loading;
    notifyListeners();
    if (_query.isEmpty) return;
    _debounce.schedule(() async {
      try {
        final list = await service.search(_query);
        if (!_active || revision != _searchRevision) return;
        _results = list;
        _searchState = list.isEmpty ? SocialState.empty : SocialState.success;
      } on SocialFailure catch (failure) {
        if (!_active || revision != _searchRevision) return;
        _error = failure;
        _searchState = SocialState.error;
      }
      notifyListeners();
    });
  }

  Future<void> loadSuggestions() async {
    if (!_active) return;
    final revision = ++_suggestionRevision;
    try {
      final list = await service.suggestions();
      if (!_active || revision != _suggestionRevision) return;
      _suggestions = list;
    } on SocialFailure catch (failure) {
      if (!_active || revision != _suggestionRevision) return;
      _suggestions = const [];
      _error = failure;
    }
    notifyListeners();
  }

  Future<void> request(String id) => _change(id, FriendshipStatus.pending);
  Future<void> accept(String id) => _change(id, FriendshipStatus.accepted);
  Future<void> reject(String id) => _change(id, FriendshipStatus.rejected);
  Future<void> cancel(String id) => _change(id, FriendshipStatus.cancelled);
  Future<void> block(String id) => _change(id, FriendshipStatus.blocked);
  Future<void> _change(String id, FriendshipStatus status) =>
      _run(() => service.changeFriendship(id, status));
  Future<void> remove(String id) =>
      _run(() => service.manage(id, FriendAction.remove));
  Future<void> unblock(String id) =>
      _run(() => service.manage(id, FriendAction.unblock));
  Future<void> favorite(String id, bool value) => _run(() =>
      service.manage(id, value ? FriendAction.favorite : FriendAction.unfavorite));
  Future<void> react(SocialActivity item, Motivation? value) =>
      _run(() => service.react(item, value));
  Future<void> savePreferences(SocialPreferences preferences) =>
      _run(() => service.savePreferences(preferences));

  Future<void> refresh({String? cursor}) => _run(null, cursor: cursor);

  Future<void> _run(Future<void> Function()? action, {String? cursor}) async {
    if (!_active) return;
    final revision = ++_revision;
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      if (action != null) await action();
      if (!_active || revision != _revision) return;
      final result = await service.overview(cursor: cursor);
      if (_active && revision == _revision) _data = result;
    } on SocialFailure catch (failure) {
      if (!_active || revision != _revision) return;
      _data = null;
      _error = failure;
    } finally {
      if (_active && revision == _revision) {
        _loading = false;
        notifyListeners();
      }
    }
  }

  void _clearData() {
    _revision++;
    _searchRevision++;
    _suggestionRevision++;
    _debounce.cancel();
    _data = null;
    _error = null;
    _query = '';
    _results = const [];
    _suggestions = const [];
    _searchState = SocialState.idle;
    _loading = false;
  }

  void _clear() {
    unawaited(_subscription.cancel());
    _clearData();
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    service.session.removeListener(_clear);
    _disposed = true;
    _clear();
    super.dispose();
  }
}
