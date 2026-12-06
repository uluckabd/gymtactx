import '../../explore/controller/explore_favorites_controller.dart';
import '../../home/controller/gym_feedback_controller.dart';
import '../../home/data/home_mock_data.dart';
import '../../notifications/controller/notification_controller.dart';

typedef SessionIdentity = ({String accountId, String gymId, String memberId});

class AppSession {
  AppSession();

  static final shared = AppSession();
  static const SessionIdentity demoIdentity = (
    accountId: 'demo',
    gymId: HomeMockData.demoGymId,
    memberId: HomeMockData.demoMemberId,
  );

  final notifications = NotificationController();
  final favorites = ExploreFavoritesController();
  final feedback = GymFeedbackController();

  SessionIdentity? _identity = demoIdentity;
  SessionIdentity? get identity => _identity;

  void start(SessionIdentity identity) {
    end();
    _identity = identity;
    notifications.initializeDemoNotifications();
  }

  void startDemo(String accountId) => start((
    accountId: accountId,
    gymId: demoIdentity.gymId,
    memberId: demoIdentity.memberId,
  ));

  void end() {
    _identity = null;
    notifications.clearNotifications();
    favorites.clearFavorites();
    feedback.clearFeedbackEntries();
  }

  void dispose() {
    notifications.dispose();
    favorites.dispose();
    feedback.dispose();
  }
}
