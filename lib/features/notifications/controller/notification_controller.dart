import 'package:flutter/foundation.dart';

import '../data/notification_mock_data.dart';
import '../model/app_notification.dart';
import '../model/notification_preferences.dart';
import '../model/notification_type.dart';

enum NotificationFilter { all, unread, gym, personal }

class NotificationController extends ChangeNotifier {
  NotificationController() {
    _notifications.addAll(_mockData.getNotifications());
    _sortNotifications();
    _refreshCache();
  }

  static final NotificationController instance = NotificationController();

  final NotificationMockData _mockData = const NotificationMockData();

  final List<AppNotification> _notifications = [];

  final Map<NotificationFilter, List<AppNotification>> _filterCache = {};

  List<AppNotification> _notificationSnapshot = const [];

  int _unreadCount = 0;

  NotificationPreferences _preferences = const NotificationPreferences();

  // Getter metotları

  List<AppNotification> get notifications => _notificationSnapshot;

  NotificationPreferences get preferences => _preferences;

  int get unreadCount => _unreadCount;

  bool get _hasUnreadNotifications => _unreadCount > 0;

  // Önbellek yönetimi

  void _refreshCache() {
    _filterCache.clear();

    _notificationSnapshot = List<AppNotification>.unmodifiable(_notifications);

    _unreadCount = 0;

    for (final notification in _notifications) {
      if (!notification.isRead) {
        _unreadCount++;
      }
    }
  }

  void _notifyNotificationsChanged() {
    _refreshCache();
    notifyListeners();
  }

  // Bildirim filtreleme

  List<AppNotification> getFilteredNotifications(NotificationFilter filter) {
    if (filter == NotificationFilter.all) {
      return notifications;
    }

    return _filterCache.putIfAbsent(
      filter,
      () => _createFilteredNotifications(filter),
    );
  }

  List<AppNotification> _createFilteredNotifications(
    NotificationFilter filter,
  ) {
    switch (filter) {
      case NotificationFilter.all:
        return notifications;

      case NotificationFilter.unread:
        return List<AppNotification>.unmodifiable(
          _notifications.where((notification) => !notification.isRead),
        );

      case NotificationFilter.gym:
        return List<AppNotification>.unmodifiable(
          _notifications.where(
            (notification) => _isGymNotification(notification.type),
          ),
        );

      case NotificationFilter.personal:
        return List<AppNotification>.unmodifiable(
          _notifications.where(
            (notification) => _isPersonalNotification(notification.type) ||
                notification.id.startsWith('social:'),
          ),
        );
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

    _notifyNotificationsChanged();
  }

  // Tüm bildirimleri okundu olarak işaretleme

  void markAllAsRead() {
    if (!_hasUnreadNotifications) return;

    for (int i = 0; i < _notifications.length; i++) {
      if (!_notifications[i].isRead) {
        _notifications[i] = _notifications[i].copyWith(isRead: true);
      }
    }

    _notifyNotificationsChanged();
  }

  // Yeni bildirim ekleme

  void addNotification(AppNotification notification) {
    if (!_preferences.isEnabled(notification.type)) {
      return;
    }

    final alreadyExists = _notifications.any(
      (item) => item.id == notification.id,
    );

    if (alreadyExists) return;

    _notifications.add(notification);
    _sortNotifications();

    _notifyNotificationsChanged();
  }

  // Bildirim silme

  void removeNotification(String notificationId) {
    final previousLength = _notifications.length;

    _notifications.removeWhere(
      (notification) => notification.id == notificationId,
    );

    if (previousLength == _notifications.length) return;

    _notifyNotificationsChanged();
  }

  // Bildirim tercihlerini güncelleme

  void updatePreferences(NotificationPreferences preferences) {
    final hasChanges = NotificationType.values.any(
      (type) => _preferences.isEnabled(type) != preferences.isEnabled(type),
    );

    if (!hasChanges) return;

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
    const defaults = NotificationPreferences();
    if (_notifications.isEmpty &&
        NotificationType.values.every(
          (type) => _preferences.isEnabled(type) == defaults.isEnabled(type),
        )) {
      return;
    }
    _notifications.clear();
    _preferences = defaults;

    _notifyNotificationsChanged();
  }

  // Demo bildirimlerini yükleme

  void initializeDemoNotifications() {
    if (_notifications.isNotEmpty) return;

    _notifications.addAll(_mockData.getNotifications());
    _sortNotifications();

    _notifyNotificationsChanged();
  }
}
