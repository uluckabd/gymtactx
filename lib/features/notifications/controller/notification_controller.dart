import 'package:flutter/foundation.dart';

import '../data/notification_mock_data.dart';
import '../model/app_notification.dart';
import '../model/notification_preferences.dart';
import '../model/notification_type.dart';

enum NotificationFilter { all, unread, gym, personal }

class NotificationController extends ChangeNotifier {
  NotificationController._() {
    _notifications.addAll(_mockData.getNotifications());
    _sortNotifications();
  }

  static final NotificationController instance = NotificationController._();

  final NotificationMockData _mockData = const NotificationMockData();

  final List<AppNotification> _notifications = [];

  NotificationPreferences _preferences = const NotificationPreferences();

  // Getter metotları

  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  NotificationPreferences get preferences => _preferences;

  int get unreadCount {
    return _notifications.where((notification) => !notification.isRead).length;
  }

  bool get hasUnreadNotifications => unreadCount > 0;

  // Bildirim filtreleme

  List<AppNotification> getFilteredNotifications(NotificationFilter filter) {
    switch (filter) {
      case NotificationFilter.all:
        return notifications;

      case NotificationFilter.unread:
        return _notifications
            .where((notification) => !notification.isRead)
            .toList();

      case NotificationFilter.gym:
        return _notifications
            .where((notification) => _isGymNotification(notification.type))
            .toList();

      case NotificationFilter.personal:
        return _notifications
            .where((notification) => _isPersonalNotification(notification.type))
            .toList();
    }
  }

  bool _isGymNotification(NotificationType type) {
    return type == NotificationType.gymAnnouncement ||
        type == NotificationType.membership ||
        type == NotificationType.gymFeedback ||
        type == NotificationType.campaign;
  }

  bool _isPersonalNotification(NotificationType type) {
    return type == NotificationType.workout ||
        type == NotificationType.personalRecord ||
        type == NotificationType.aiAnalysis;
  }

  // Bildirimi okundu olarak işaretleme

  void markAsRead(String notificationId) {
    final index = _notifications.indexWhere(
      (notification) => notification.id == notificationId,
    );

    if (index == -1 || _notifications[index].isRead) {
      return;
    }

    _notifications[index] = _notifications[index].copyWith(isRead: true);

    notifyListeners();
  }

  // Tüm bildirimleri okundu olarak işaretleme

  void markAllAsRead() {
    if (!hasUnreadNotifications) {
      return;
    }

    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }

    notifyListeners();
  }

  // Yeni bildirim ekleme

  void addNotification(AppNotification notification) {
    if (!_preferences.isEnabled(notification.type)) {
      return;
    }

    final bool alreadyExists = _notifications.any(
      (item) => item.id == notification.id,
    );

    if (alreadyExists) {
      return;
    }

    _notifications.add(notification);
    _sortNotifications();

    notifyListeners();
  }

  // Bildirim silme

  void removeNotification(String notificationId) {
    final int previousLength = _notifications.length;

    _notifications.removeWhere(
      (notification) => notification.id == notificationId,
    );

    if (previousLength != _notifications.length) {
      notifyListeners();
    }
  }

  // Bildirim tercihlerini güncelleme

  void updatePreferences(NotificationPreferences preferences) {
    _preferences = preferences;

    notifyListeners();
  }

  // Bildirimleri yeniden eskiye sıralama

  void _sortNotifications() {
    _notifications.sort(
      (first, second) => second.createdAt.compareTo(first.createdAt),
    );
  }

  // Oturum kapatıldığında bildirimleri temizleme

  void clearNotifications() {
    _notifications.clear();
    _preferences = const NotificationPreferences();

    notifyListeners();
  }

  void initializeDemoNotifications() {
    if (_notifications.isNotEmpty) {
      return;
    }

    _notifications.addAll(_mockData.getNotifications());

    _sortNotifications();

    notifyListeners();
  }
}
