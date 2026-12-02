import 'package:flutter/foundation.dart';

import '../data/home_mock_data.dart';
import '../model/gym_feedback.dart';

class GymFeedbackController extends ChangeNotifier {
  GymFeedbackController._();

  static final GymFeedbackController instance = GymFeedbackController._();

  final HomeMockData _mockData = const HomeMockData();

  final List<GymFeedback> _feedbacks = [];

  final Set<String> _initializedAccounts = {};

  int _idCounter = 0;

  // Kullanıcıya ait örnek bildirimleri yükleme

  void initialize({required String? gymId, required String? memberId}) {
    if (gymId == null || memberId == null) return;

    final String accountKey = '$gymId:$memberId';

    if (_initializedAccounts.contains(accountKey)) {
      return;
    }

    _feedbacks.addAll(
      _mockData.getGymFeedbacks(gymId: gymId, memberId: memberId),
    );

    _initializedAccounts.add(accountKey);
  }

  // Kullanıcıya ait bildirimler

  List<GymFeedback> getFeedbacks({
    required String? gymId,
    required String? memberId,
  }) {
    if (gymId == null || memberId == null) {
      return [];
    }

    return _feedbacks.where((feedback) {
      return feedback.gymId == gymId && feedback.memberId == memberId;
    }).toList()..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // Son bildirim

  GymFeedback? getLatestFeedback({
    required String? gymId,
    required String? memberId,
  }) {
    final List<GymFeedback> feedbacks = getFeedbacks(
      gymId: gymId,
      memberId: memberId,
    );

    if (feedbacks.isEmpty) return null;

    return feedbacks.first;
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
      imagePaths: List.unmodifiable(imagePaths),
    );

    _feedbacks.add(feedback);

    notifyListeners();

    return feedback;
  }

  // Gelecekte salon yönetimi tarafından kullanılacak

  void updateFeedbackStatus({
    required String feedbackId,
    required GymFeedbackStatus status,
    String? managementResponse,
  }) {
    final int index = _feedbacks.indexWhere(
      (feedback) => feedback.id == feedbackId,
    );

    if (index == -1) return;

    _feedbacks[index] = _feedbacks[index].copyWith(
      status: status,
      managementResponse: managementResponse,
      updatedAt: DateTime.now(),
    );

    notifyListeners();
  }

  // Oturum kapatıldığında kullanılacak

  void clearFeedbacks() {
    _feedbacks.clear();
    _initializedAccounts.clear();

    notifyListeners();
  }
}
