import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.memberName,
    required this.date,
    required this.onProfileTap,
    this.profileImagePath,
  });

  final String memberName;
  final DateTime date;
  final VoidCallback onProfileTap;
  final String? profileImagePath;

  final AppStrings _strings = const AppStrings();

  final double _avatarSize = 56;

  static const List<String> _weekdays = [
    'Pazartesi',
    'Salı',
    'Çarşamba',
    'Perşembe',
    'Cuma',
    'Cumartesi',
    'Pazar',
  ];

  static const List<String> _months = [
    'Ocak',
    'Şubat',
    'Mart',
    'Nisan',
    'Mayıs',
    'Haziran',
    'Temmuz',
    'Ağustos',
    'Eylül',
    'Ekim',
    'Kasım',
    'Aralık',
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: _buildGreeting(context)),
        const SizedBox(width: 12),
        _buildProfileAvatar(context),
      ],
    );
  }

  Widget _buildGreeting(BuildContext context) {
    final theme = Theme.of(context);

    final String displayName = memberName.trim().isEmpty
        ? _strings.athlete
        : memberName.trim();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _formattedDate,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${_strings.greeting}, $displayName! 👋',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _strings.homeMotivation,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileAvatar(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onProfileTap,
        child: Ink(
          width: _avatarSize,
          height: _avatarSize,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colorScheme.surface,
            border: Border.all(color: theme.colorScheme.primary, width: 1.5),
          ),
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: ClipOval(child: _buildProfileImage(context)),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileImage(BuildContext context) {
    final String? imagePath = profileImagePath;

    if (imagePath == null || imagePath.isEmpty) {
      return _buildPlaceholder(context);
    }

    return Image.asset(
      imagePath,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _buildPlaceholder(context);
      },
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      color: theme.colorScheme.primary.withValues(alpha: 0.08),
      child: Icon(
        Icons.person_outline_rounded,
        size: 30,
        color: theme.colorScheme.primary,
      ),
    );
  }

  String get _formattedDate {
    final String weekday = _weekdays[date.weekday - 1];
    final String month = _months[date.month - 1];

    return '$weekday, ${date.day} $month';
  }
}
