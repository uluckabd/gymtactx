import '../data/demo_account.dart';
import 'app_session.dart';

enum StartupDestination { main, coach, login }

class StartupPolicy {
  const StartupPolicy.demo() : destination = StartupDestination.main,
      _preview = true;

  const StartupPolicy.restored({required bool hasSession})
    : _preview = false,
      destination = hasSession
          ? StartupDestination.main
          : StartupDestination.login;

  final StartupDestination destination;
  final bool _preview;

  StartupDestination resolve(AppSession session, {required bool demoMode}) {
    if (_preview) {
      return demoMode ? StartupDestination.login : StartupDestination.main;
    }
    if (destination == StartupDestination.login || session.identity == null) {
      return StartupDestination.login;
    }
    if (session.kind == SessionKind.verified && !demoMode) {
      return StartupDestination.main;
    }
    if (!demoMode) return StartupDestination.login;
    return switch (session.demoRole) {
      DemoAccountRole.coach => StartupDestination.coach,
      DemoAccountRole.member => StartupDestination.main,
      null => StartupDestination.login,
    };
  }
}
