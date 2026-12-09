import 'package:gymtactx/features/coach/lessons/model/coach_lesson.dart';
import 'package:gymtactx/features/notifications/model/app_notification.dart';
import 'package:gymtactx/features/notifications/model/notification_type.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class CoachLessonNotificationService {
  CoachLessonNotificationService({required this.gymId});

  static const _strings = AppStrings();

  final String gymId;

  final _notifications = <String, _TargetedLessonNotification>{};

  bool publishLessonCreated(CoachLesson lesson) {
    if (!lesson.isValid || !lesson.isActive || lesson.gymId != gymId) {
      return false;
    }

    final notificationId = 'lesson_created_${lesson.id}';

    if (_notifications.containsKey(notificationId)) {
      return false;
    }

    final notification = AppNotification(
      id: notificationId,
      type: lesson.isIndividual
          ? NotificationType.workout
          : NotificationType.gymAnnouncement,
      title: lesson.isIndividual
          ? _strings.coachIndividualLessonNotificationTitle
          : _strings.coachGroupLessonNotificationTitle,
      message: _buildMessage(lesson),
      createdAt: DateTime.now(),
      relatedId: lesson.id,
    );

    _notifications[notificationId] = _TargetedLessonNotification(
      notification: notification,
      gymId: lesson.gymId,
      recipientUserId: lesson.recipient?.userId,
    );

    return true;
  }

  // Öğrencinin görebileceği bildirimler

  List<AppNotification> getNotificationsForMember({
    required String gymId,
    required String userId,
  }) {
    if (gymId != this.gymId || userId.trim().isEmpty) {
      return const [];
    }

    final notifications = _notifications.values
        .where(
          (item) =>
              item.gymId == gymId &&
              (item.recipientUserId == null || item.recipientUserId == userId),
        )
        .map((item) => item.notification)
        .toList();

    notifications.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return List.unmodifiable(notifications);
  }

  String _buildMessage(CoachLesson lesson) {
    final duration =
        '${lesson.durationMinutes} '
        '${_strings.coachLessonMinutes}';

    if (lesson.isIndividual) {
      return '${_strings.coachIndividualLessonNotificationBody}'
          ' ${lesson.name}. $duration.';
    }

    return '${_strings.coachGroupLessonNotificationBody}'
        ' ${lesson.name}. '
        '${lesson.capacity} ${_strings.coachLessonCapacity}'
        ' • $duration.';
  }
}

class _TargetedLessonNotification {
  const _TargetedLessonNotification({
    required this.notification,
    required this.gymId,
    this.recipientUserId,
  });

  final AppNotification notification;
  final String gymId;
  final String? recipientUserId;
}
