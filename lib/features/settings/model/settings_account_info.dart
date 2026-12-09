class SettingsAccountInfo {
  const SettingsAccountInfo({
    required this.title,
    required this.subtitle,
    this.profileImageUrl,
  });

  final String title;
  final String subtitle;
  final String? profileImageUrl;
}
