import 'dart:async';

import 'package:gymtactx/product/state/save_operation.dart';
import 'package:flutter/foundation.dart';

import '../data/home_mock_data.dart';
import '../model/gym_feedback.dart';

class GymFeedbackController extends ChangeNotifier {
  GymFeedbackController({FutureOr<void> Function(GymFeedback)? persist})
    : _persist = persist;

  final FutureOr<void> Function(GymFeedback)? _persist;
  var _save = SaveOperation<GymFeedback>();
  int _generation = 0;

  static final GymFeedbackController instance = GymFeedbackController();

  final HomeMockData _mockData = const HomeMockData();

  final List<GymFeedback> _feedbackEntries = [];

  final Set<({String gymId, String memberId})> _initializedAccounts = {};

  final Map<({String gymId, String memberId}), List<GymFeedback>>
  _feedbackCache = {};

  int _idCounter = 0;

  // Kullanıcıya ait örnek bildirimleri yükleme

  void initialize({required String? gymId, required String? memberId}) {
    if (gymId == null || memberId == null) return;

    final accountKey = (gymId: gymId, memberId: memberId);

    if (_initializedAccounts.contains(accountKey)) {
      return;
    }

    _feedbackEntries.addAll(
      _mockData.getGymFeedbacks(gymId: gymId, memberId: memberId),
    );

    _initializedAccounts.add(accountKey);
    _feedbackCache.remove(accountKey);
  }

  // Kullanıcıya ait bildirimler

  List<GymFeedback> getFeedbackEntries({
    required String? gymId,
    required String? memberId,
  }) {
    if (gymId == null || memberId == null) {
      return const <GymFeedback>[];
    }

    final accountKey = (gymId: gymId, memberId: memberId);

    return _feedbackCache.putIfAbsent(accountKey, () {
      final feedbackEntries = _feedbackEntries.where((feedback) {
        return feedback.gymId == gymId && feedback.memberId == memberId;
      }).toList();

      feedbackEntries.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return List<GymFeedback>.unmodifiable(feedbackEntries);
    });
  }

  // Son bildirim

  GymFeedback? getLatestFeedback({
    required String? gymId,
    required String? memberId,
  }) {
    final feedbackEntries = getFeedbackEntries(
      gymId: gymId,
      memberId: memberId,
    );

    return feedbackEntries.isEmpty ? null : feedbackEntries.first;
  }

  // Kullanıcıya ait önbelleği temizleme

  void _invalidateAccountCache({
    required String gymId,
    required String memberId,
  }) {
    _feedbackCache.remove((gymId: gymId, memberId: memberId));
  }

  // Yeni bildirim oluşturma

  GymFeedback createFeedback({
    required String gymId,
    required String memberId,
    required String title,
    required String description,
    required GymFeedbackCategory category,
    String? equipmentId,
    List<String> imagePaths = const [],
  }) {
    final feedback = draftFeedback(
      gymId: gymId,
      memberId: memberId,
      title: title,
      description: description,
      category: category,
      equipmentId: equipmentId,
      imagePaths: imagePaths,
    );
    _add(feedback);
    return feedback;
  }

  GymFeedback draftFeedback({
    required String gymId,
    required String memberId,
    required String title,
    required String description,
    required GymFeedbackCategory category,
    String? equipmentId,
    List<String> imagePaths = const [],
  }) {
    final DateTime now = DateTime.now();

    return GymFeedback(
      id: 'feedback_${now.microsecondsSinceEpoch}_${_idCounter++}',
      gymId: gymId,
      memberId: memberId,
      title: title.trim(),
      description: description.trim(),
      category: category,
      status: GymFeedbackStatus.pending,
      createdAt: now,
      equipmentId: equipmentId,
      imagePaths: List<String>.unmodifiable(imagePaths),
    );
  }

  Future<SaveResult> saveFeedback(
    GymFeedback feedback, {
    required bool Function() isCurrent,
  }) {
    final generation = _generation;
    return _save.run(
      feedback,
      persist: _persist,
      isCurrent: () => generation == _generation && isCurrent(),
      commit: _add,
    );
  }

  void _add(GymFeedback feedback) {
    _feedbackEntries.add(feedback);

    _invalidateAccountCache(gymId: feedback.gymId, memberId: feedback.memberId);
    notifyListeners();
  }

  // Gelecekte salon yönetimi tarafından kullanılacak

  void updateFeedbackStatus({
    required String feedbackId,
    required GymFeedbackStatus status,
    String? managementResponse,
  }) {
    final index = _feedbackEntries.indexWhere(
      (feedback) => feedback.id == feedbackId,
    );

    if (index == -1) return;

    final current = _feedbackEntries[index];

    _feedbackEntries[index] = current.copyWith(
      status: status,
      managementResponse: managementResponse,
      updatedAt: DateTime.now(),
    );

    _invalidateAccountCache(gymId: current.gymId, memberId: current.memberId);

    notifyListeners();
  }

  // Oturum kapatıldığında kullanılacak

  void clearFeedbackEntries() {
    _generation++;
    _save = SaveOperation<GymFeedback>();
    final hadData =
        _feedbackEntries.isNotEmpty || _initializedAccounts.isNotEmpty;

    _feedbackEntries.clear();
    _initializedAccounts.clear();
    _feedbackCache.clear();

    _idCounter = 0;

    if (hadData) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _generation++;
    super.dispose();
  }
}
