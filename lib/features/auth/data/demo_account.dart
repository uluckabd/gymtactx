enum DemoAccountRole { member, coach }

class DemoAccount {
  const DemoAccount._(this.username, this.role);

  static const coachId = 'coach_001';
  static const coachUsername = 'antrenor';
  static const _password = '123456';

  static const _accounts = {
    'uye': DemoAccount._('uye', DemoAccountRole.member),
    coachUsername: DemoAccount._(coachUsername, DemoAccountRole.coach),
  };

  final String username;
  final DemoAccountRole role;

  static DemoAccount? find(String username) {
    final name = username.trim().toLowerCase();
    return _accounts[switch (name) {
      'antrenör' => coachUsername,
      'üye' => 'uye',
      _ => name,
    }];
  }

  bool matchesPassword(String password) => password == _password;
}
