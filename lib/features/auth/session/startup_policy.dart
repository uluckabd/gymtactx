enum StartupDestination { main, login }

class StartupPolicy {
  const StartupPolicy.demo() : destination = StartupDestination.main;

  const StartupPolicy.restored({required bool hasSession})
    : destination = hasSession
          ? StartupDestination.main
          : StartupDestination.login;

  final StartupDestination destination;
}
