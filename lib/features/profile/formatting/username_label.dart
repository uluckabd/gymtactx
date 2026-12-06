String formatUsername(String value) {
  final username = value.trim();
  return username.startsWith('@') ? username : '@$username';
}
