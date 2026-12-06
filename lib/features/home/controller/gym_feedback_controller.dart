import 'package:flutter/foundation.dart';

import '../data/home_mock_data.dart';
import '../model/gym_feedback.dart';

class GymFeedbackController extends ChangeNotifier {
  GymFeedbackController._();

  static final GymFeedbackController instance = GymFeedbackController._();

  final HomeMockData _mockData = const HomeMockData();

  final List<GymFeedback> _feedbacks = [];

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

    _feedbacks.addAll(
      _mockData.getGymFeedbacks(gymId: gymId, memberId: memberId),
    );

    _initializedAccounts.add(accountKey);
    _feedbackCache.remove(accountKey);
  }

  // Kullanıcıya ait bildirimler

  List<GymFeedback> getFeedbacks({
    required String? gymId,
    required String? memberId,
  }) {
    if (gymId == null || memberId == null) {
      return const <GymFeedback>[];
    }

    final accountKey = (gymId: gymId, memberId: memberId);

    return _feedbackCache.putIfAbsent(accountKey, () {
      final feedbacks = _feedbacks.where((feedback) {
        return feedback.gymId == gymId && feedback.memberId == memberId;
      }).toList();

      feedbacks.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return List<GymFeedback>.unmodifiable(feedbacks);
    });
  }

  // Son bildirim

  GymFeedback? getLatestFeedback({
    required String? gymId,
    required String? memberId,
  }) {
    final feedbacks = getFeedbacks(gymId: gymId, memberId: memberId);

    return feedbacks.isEmpty ? null : feedbacks.first;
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
    final DateTime now = DateTime.now();

    final GymFeedback feedback = GymFeedback(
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

    _feedbacks.add(feedback);

    _invalidateAccountCache(gymId: gymId, memberId: memberId);

    notifyListeners();

    return feedback;
  }

  // Gelecekte salon yönetimi tarafından kullanılacak

  void updateFeedbackStatus({
    required String feedbackId,
    required GymFeedbackStatus status,
    String? managementResponse,
  }) {
    final index = _feedbacks.indexWhere(
      (feedback) => feedback.id == feedbackId,
    );

    if (index == -1) return;

    final current = _feedbacks[index];

    _feedbacks[index] = current.copyWith(
      status: status,
      managementResponse: managementResponse,
      updatedAt: DateTime.now(),
    );

    _invalidateAccountCache(gymId: current.gymId, memberId: current.memberId);

    notifyListeners();
  }

  // Oturum kapatıldığında kullanılacak

  void clearFeedbacks() {
    final hadData = _feedbacks.isNotEmpty || _initializedAccounts.isNotEmpty;

    _feedbacks.clear();
    _initializedAccounts.clear();
    _feedbackCache.clear();

    _idCounter = 0;

    if (hadData) {
      notifyListeners();
    }
  }
}
