import 'notification_type.dart';

class NotificationPreferences {
  const NotificationPreferences({
    this.gymAnnouncements = true,
    this.workoutReminders = true,
    this.membershipReminders = true,
    this.personalRecords = true,
    this.aiAnalysis = true,
    this.gymFeedback = true,
    this.campaigns = false,
  });

  final bool gymAnnouncements;
  final bool workoutReminders;
  final bool membershipReminders;
  final bool personalRecords;
  final bool aiAnalysis;
  final bool gymFeedback;
  final bool campaigns;

  bool isEnabled(NotificationType type) {
    switch (type) {
      case NotificationType.gymAnnouncement:
        return gymAnnouncements;

      case NotificationType.workout:
        return workoutReminders;

      case NotificationType.membership:
        return membershipReminders;

      case NotificationType.personalRecord:
        return personalRecords;

      case NotificationType.aiAnalysis:
        return aiAnalysis;

      case NotificationType.gymFeedback:
        return gymFeedback;

      case NotificationType.campaign:
        return campaigns;

      case NotificationType.system:
        return true;
    }
  }

  NotificationPreferences copyWith({
    bool? gymAnnouncements,
    bool? workoutReminders,
    bool? membershipReminders,
    bool? personalRecords,
    bool? aiAnalysis,
    bool? gymFeedback,
    bool? campaigns,
  }) {
    return NotificationPreferences(
      gymAnnouncements: gymAnnouncements ?? this.gymAnnouncements,
      workoutReminders: workoutReminders ?? this.workoutReminders,
      membershipReminders: membershipReminders ?? this.membershipReminders,
      personalRecords: personalRecords ?? this.personalRecords,
      aiAnalysis: aiAnalysis ?? this.aiAnalysis,
      gymFeedback: gymFeedback ?? this.gymFeedback,
      campaigns: campaigns ?? this.campaigns,
    );
  }
}
