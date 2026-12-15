import '../../social/service/demo_social_bridge.dart';
import 'package:flutter/foundation.dart';
import '../data/demo_account.dart';
import '../../explore/controller/explore_favorites_controller.dart';
import '../../home/controller/gym_feedback_controller.dart';
import '../../home/data/home_mock_data.dart';
import '../../notifications/controller/notification_controller.dart';
import 'package:gymtactx/features/workout/data/workout_history_store.dart';

typedef SessionIdentity = ({String accountId, String gymId, String memberId});

enum SessionKind { demo, verified }

class AppSession extends ChangeNotifier {
  AppSession();

  DemoSocialBridge? _social;
  DemoSocialBridge? get social =>
      _social ??= DemoSocialBridge.attach(this);

  static final shared = AppSession();
  static const SessionIdentity demoIdentity = (
    accountId: 'demo',
    gymId: HomeMockData.demoGymId,
    memberId: HomeMockData.demoMemberId,
  );

  final notifications = NotificationController();
  final favorites = ExploreFavoritesController();
  final feedback = GymFeedbackController();
  WorkoutHistoryStore _workoutHistory = WorkoutHistoryStore();

  WorkoutHistoryStore get workoutHistory => _workoutHistory;

  SessionIdentity? _identity = demoIdentity;
  SessionIdentity? get identity => _identity;

  SessionKind? _kind = SessionKind.demo;
  SessionKind? get kind => _kind;
  DemoAccountRole? get demoRole => _kind == SessionKind.demo &&
          _identity?.gymId == demoIdentity.gymId
      ? DemoAccount.find(_identity?.accountId ?? '')?.role
      : null;

  int _generation = 0;
  int get generation => _generation;

  bool isCurrent(int generation) => _generation == generation;

  void start(SessionIdentity identity) => _start(identity, SessionKind.demo);

  void startVerified(SessionIdentity identity) =>
      _start(identity, SessionKind.verified);

  void _start(SessionIdentity identity, SessionKind kind) {
    end();
    _identity = identity;
    _kind = kind;
    if (kind == SessionKind.demo) {
      notifications.initializeDemoNotifications();
      _social = DemoSocialBridge.attach(this);
    }
  }

  void startDemo(String accountId) => start((
    accountId: DemoAccount.find(accountId)?.username ?? accountId,
    gymId: demoIdentity.gymId,
    memberId: demoIdentity.memberId,
  ));

  void end() {
    _social?.dispose();
    _social = null;
    _generation++;
    _identity = null;
    _kind = null;
    _workoutHistory = WorkoutHistoryStore();
    notifications.clearNotifications();
    favorites.clearFavorites();
    feedback.clearFeedbackEntries();
    notifyListeners();
  }

  @override
  void dispose() {
    _social?.dispose();
    _social = null;
    _generation++;
    _identity = null;
    _kind = null;
    _workoutHistory = WorkoutHistoryStore();
    notifications.dispose();
    favorites.dispose();
    feedback.dispose();
    notifyListeners();
    super.dispose();
  }
}
