import 'notification_type.dart';

class NotificationPreferences {
  const NotificationPreferences({
    this.areGymAnnouncementsEnabled = true,
    this.areWorkoutRemindersEnabled = true,
    this.areMembershipRemindersEnabled = true,
    this.arePersonalRecordNotificationsEnabled = true,
    this.areAiAnalysisNotificationsEnabled = true,
    this.areGymFeedbackNotificationsEnabled = true,
    this.areCampaignNotificationsEnabled = false,
  });

  final bool areGymAnnouncementsEnabled;
  final bool areWorkoutRemindersEnabled;
  final bool areMembershipRemindersEnabled;
  final bool arePersonalRecordNotificationsEnabled;
  final bool areAiAnalysisNotificationsEnabled;
  final bool areGymFeedbackNotificationsEnabled;
  final bool areCampaignNotificationsEnabled;

  bool isEnabled(NotificationType type) {
    switch (type) {
      case NotificationType.gymAnnouncement:
        return areGymAnnouncementsEnabled;

      case NotificationType.workout:
        return areWorkoutRemindersEnabled;

      case NotificationType.membership:
        return areMembershipRemindersEnabled;

      case NotificationType.personalRecord:
        return arePersonalRecordNotificationsEnabled;

      case NotificationType.aiAnalysis:
        return areAiAnalysisNotificationsEnabled;

      case NotificationType.gymFeedback:
        return areGymFeedbackNotificationsEnabled;

      case NotificationType.campaign:
        return areCampaignNotificationsEnabled;

      case NotificationType.system:
        return true;
    }
  }

  NotificationPreferences copyWith({
    bool? areGymAnnouncementsEnabled,
    bool? areWorkoutRemindersEnabled,
    bool? areMembershipRemindersEnabled,
    bool? arePersonalRecordNotificationsEnabled,
    bool? areAiAnalysisNotificationsEnabled,
    bool? areGymFeedbackNotificationsEnabled,
    bool? areCampaignNotificationsEnabled,
  }) {
    return NotificationPreferences(
      areGymAnnouncementsEnabled: areGymAnnouncementsEnabled ?? this.areGymAnnouncementsEnabled,
      areWorkoutRemindersEnabled: areWorkoutRemindersEnabled ?? this.areWorkoutRemindersEnabled,
      areMembershipRemindersEnabled: areMembershipRemindersEnabled ?? this.areMembershipRemindersEnabled,
      arePersonalRecordNotificationsEnabled: arePersonalRecordNotificationsEnabled ?? this.arePersonalRecordNotificationsEnabled,
      areAiAnalysisNotificationsEnabled: areAiAnalysisNotificationsEnabled ?? this.areAiAnalysisNotificationsEnabled,
      areGymFeedbackNotificationsEnabled: areGymFeedbackNotificationsEnabled ?? this.areGymFeedbackNotificationsEnabled,
      areCampaignNotificationsEnabled: areCampaignNotificationsEnabled ?? this.areCampaignNotificationsEnabled,
    );
  }
}
