import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../../achievements/widget/achievement_badge.dart';
import '../model/user_profile.dart';

class ProfileInformationCard extends StatelessWidget {
  const ProfileInformationCard({
    super.key,
    required this.profile,
    required this.onEditPressed,
    required this.onAchievementsPressed,
  });

  final UserProfile profile;
  final VoidCallback onEditPressed;
  final VoidCallback onAchievementsPressed;

  final _strings = const AppStrings();

  final double _padding = 16;
  final double _radius = 16;
  final double _sectionSpacing = 16;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.055),
      shape: _buildCardShape(context),
      child: Padding(
        padding: EdgeInsets.all(_padding),
        child: Column(
          children: [
            _buildProfileHeader(context),
            const Divider(height: 32),
            _buildAchievements(context),
            SizedBox(height: _sectionSpacing),
            _buildStatistics(),
          ],
        ),
      ),
    );
  }

  RoundedRectangleBorder _buildCardShape(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
      side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.25)),
    );
  }

  // Profil bilgileri

  Widget _buildProfileHeader(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        SizedBox(width: double.infinity, child: _buildUserInformation(context)),
        Positioned(
          top: 0,
          right: 0,
          child: IconButton(
            onPressed: onEditPressed,
            tooltip: _strings.editProfile,
            icon: const Icon(Icons.edit_outlined),
          ),
        ),
      ],
    );
  }

  Widget _buildUserInformation(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      children: [
        _ProfileAvatar(imageUrl: profile.profileImageUrl),
        const SizedBox(height: 12),
        Text(
          _formattedUsername,
          textAlign: TextAlign.center,
          style: textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        Text(
          profile.fullName,
          textAlign: TextAlign.center,
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        _buildGymInformation(context),
      ],
    );
  }

  Widget _buildGymInformation(BuildContext context) {
    final String gymName = profile.hasGymMembership
        ? profile.gymName!.trim()
        : _strings.noGymMembership;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.fitness_center,
          size: 16,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            gymName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }

  String get _formattedUsername {
    final String username = profile.username.trim();

    if (username.startsWith('@')) {
      return username;
    }

    return '@$username';
  }

  // Kazanılan rozetler

  Widget _buildAchievements(BuildContext context) {
    if (profile.earnedAchievements.isEmpty) {
      return Text(
        _strings.noAchievements,
        style: Theme.of(context).textTheme.bodySmall,
      );
    }

    return InkWell(
      onTap: onAchievementsPressed,
      borderRadius: BorderRadius.circular(_radius),
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          ...profile.latestAchievements.map(
            (achievement) =>
                AchievementBadge(achievement: achievement, size: 52),
          ),
          if (profile.remainingBadgeCount > 0) _buildRemainingBadges(context),
        ],
      ),
    );
  }

  Widget _buildRemainingBadges(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withValues(alpha: 0.08),
        shape: BoxShape.circle,
      ),
      child: Text(
        '+${profile.remainingBadgeCount}',
        style: Theme.of(
          context,
        ).textTheme.titleSmall?.copyWith(color: colorScheme.primary),
      ),
    );
  }

  // Rozet ve puan istatistikleri

  Widget _buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: _ProfileStatistic(
            title: _strings.earnedBadges,
            value: '${profile.earnedBadgeCount} / ${profile.totalBadgeCount}',
          ),
        ),
        const SizedBox(height: 40, child: VerticalDivider(width: 24)),
        Expanded(
          child: _ProfileStatistic(
            title: _strings.totalPoints,
            value: profile.totalPoints.toString(),
            isHighlighted: true,
          ),
        ),
      ],
    );
  }
}

// Profil fotoğrafı

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.imageUrl});

  final String? imageUrl;

  final double _size = 84;
  final double _borderWidth = 2;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: _size,
      height: _size,
      padding: EdgeInsets.all(_borderWidth),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colorScheme.primary, width: _borderWidth),
        color: colorScheme.primary.withValues(alpha: 0.08),
      ),
      child: ClipOval(child: _buildImage(context)),
    );
  }

  Widget _buildImage(BuildContext context) {
    final String? url = imageUrl?.trim();

    if (url == null || url.isEmpty) {
      return _buildPlaceholder(context);
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _buildPlaceholder(context);
      },
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    return Icon(
      Icons.person_outline,
      size: 42,
      color: Theme.of(context).colorScheme.primary,
    );
  }
}

// Profil istatistiği

class _ProfileStatistic extends StatelessWidget {
  const _ProfileStatistic({
    required this.title,
    required this.value,
    this.isHighlighted = false,
  });

  final String title;
  final String value;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      children: [
        Text(
          value,
          textAlign: TextAlign.center,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: isHighlighted ? colorScheme.primary : colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(title, textAlign: TextAlign.center, style: textTheme.bodySmall),
      ],
    );
  }
}
