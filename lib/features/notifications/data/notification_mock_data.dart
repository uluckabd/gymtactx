import '../model/app_notification.dart';
import '../model/notification_type.dart';

class NotificationMockData {
  const NotificationMockData();

  List<AppNotification> getNotifications() {
    final DateTime now = DateTime.now();

    final DateTime yesterday = DateTime(now.year, now.month, now.day - 1);

    return [
      AppNotification(
        id: 'notification_001',
        type: NotificationType.gymFeedback,
        title: 'Bildirimin çözüldü!',
        message:
            'Leg Press cihazıyla ilgili ilettiğin arıza bildirimi çözüldü.',
        createdAt: now.subtract(const Duration(minutes: 5)),
      ),
      AppNotification(
        id: 'notification_002',
        type: NotificationType.workout,
        title: 'Programın güncellendi',
        message: 'Antrenörün antrenman programında yeni düzenlemeler yaptı.',
        createdAt: now.subtract(const Duration(minutes: 30)),
      ),
      AppNotification(
        id: 'notification_003',
        type: NotificationType.aiAnalysis,
        title: 'Haftalık analizin hazır!',
        message: 'GymTact AI, haftalık antrenman performansını analiz etti.',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 'notification_004',
        type: NotificationType.membership,
        title: 'Üyeliğinin bitmesine 5 gün kaldı',
        message:
            'Antrenmanlarına ara vermemek için üyeliğini yenilemeyi unutma.',
        createdAt: yesterday.add(const Duration(hours: 16)),
        isRead: true,
      ),
      AppNotification(
        id: 'notification_005',
        type: NotificationType.personalRecord,
        title: 'Yeni kişisel rekor!',
        message: 'Bench Press hareketinde 90 kg ile yeni bir rekora ulaştın.',
        createdAt: yesterday.add(const Duration(hours: 12)),
        isRead: true,
      ),
      AppNotification(
        id: 'notification_006',
        type: NotificationType.gymAnnouncement,
        title: 'Salonunda yenilik var!',
        message:
            'Power Gym, yeni koşu bantlarını üyelerinin kullanımına sundu.',
        createdAt: yesterday.add(const Duration(hours: 9)),
        isRead: true,
      ),
    ];
  }
}
