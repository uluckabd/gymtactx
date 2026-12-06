import '../../notifications/model/notification_type.dart';
import '../model/navigation_tab.dart';

enum NotificationDetail { gym, feedbackHistory }

typedef NotificationDestination = ({
  NavigationTab tab,
  NotificationDetail? detail,
});

NotificationDestination? notificationDestination(NotificationType type) =>
    switch (type) {
      NotificationType.gymAnnouncement ||
      NotificationType.campaign => (tab: NavigationTab.explore, detail: null),
      NotificationType.workout => (tab: NavigationTab.workout, detail: null),
      NotificationType.personalRecord => (
        tab: NavigationTab.statistics,
        detail: null,
      ),
      NotificationType.aiAnalysis => (tab: NavigationTab.home, detail: null),
      NotificationType.membership => (
        tab: NavigationTab.profile,
        detail: NotificationDetail.gym,
      ),
      NotificationType.gymFeedback => (
        tab: NavigationTab.home,
        detail: NotificationDetail.feedbackHistory,
      ),
      NotificationType.system => null,
    };
