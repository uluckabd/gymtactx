import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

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
          child: ScaleTapAnimation(
            pressedScale: 0.90,
            child: IconButton(
              onPressed: onEditPressed,
              tooltip: _strings.editProfile,
              icon: const Icon(Icons.edit_outlined),
            ),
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

        FadeSlideAnimation(
          delay: AppAnimationDuration.staggerInterval,
          child: Text(
            _formattedUsername,
            textAlign: TextAlign.center,
            style: textTheme.headlineSmall,
          ),
        ),

        const SizedBox(height: 6),

        FadeSlideAnimation(
          delay: AppAnimationDuration.staggerInterval * 2,
          child: Text(
            profile.fullName,
            textAlign: TextAlign.center,
            style: textTheme.titleMedium,
          ),
        ),

        const SizedBox(height: 8),

        FadeSlideAnimation(
          delay: AppAnimationDuration.staggerInterval * 3,
          child: _buildGymInformation(context),
        ),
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
      return FadeSlideAnimation(
        child: Text(
          _strings.noAchievements,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      );
    }

    final achievements = profile.latestAchievements;
    return ScaleTapAnimation(
      pressedScale: 0.96,
      child: InkWell(
        onTap: onAchievementsPressed,
        borderRadius: BorderRadius.circular(_radius),
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            ...List.generate(achievements.length, (index) {
              final achievement = achievements[index];

              return FadeSlideAnimation(
                key: ValueKey(achievement.id),
                delay:
                    AppAnimationDuration.staggerInterval *
                    (index > 4 ? 4 : index),
                child: AchievementBadge(achievement: achievement, size: 52),
              );
            }),

            if (profile.remainingBadgeCount > 0)
              FadeSlideAnimation(
                delay:
                    AppAnimationDuration.staggerInterval *
                    (achievements.length > 4 ? 4 : achievements.length),
                child: _buildRemainingBadges(context),
              ),
          ],
        ),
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
            value: profile.earnedBadgeCount,
            suffix: ' / ${profile.totalBadgeCount}',
          ),
        ),
        const SizedBox(height: 40, child: VerticalDivider(width: 24)),
        Expanded(
          child: _ProfileStatistic(
            title: _strings.totalPoints,
            value: profile.totalPoints,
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

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: areAnimationsDisabled ? 1.0 : 0.65, end: 1.0),
      duration: areAnimationsDisabled
          ? Duration.zero
          : AppAnimationDuration.achievement,
      curve: AppAnimationCurve.softBounce,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Container(
        width: _size,
        height: _size,
        padding: EdgeInsets.all(_borderWidth),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: colorScheme.primary, width: _borderWidth),
          color: colorScheme.primary.withValues(alpha: 0.08),
        ),
        child: ClipOval(child: _buildImage(context)),
      ),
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
      cacheWidth: (_size * MediaQuery.devicePixelRatioOf(context)).ceil(),
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || MediaQuery.disableAnimationsOf(context)) {
          return child;
        }

        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: AppAnimationDuration.cardEntrance,
          curve: AppAnimationCurve.entrance,
          child: child,
        );
      },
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
    this.suffix = '',
    this.isHighlighted = false,
  });

  final String title;
  final int value;
  final String suffix;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        TweenAnimationBuilder<int>(
          tween: IntTween(begin: areAnimationsDisabled ? value : 0, end: value),
          duration: areAnimationsDisabled
              ? Duration.zero
              : AppAnimationDuration.progress,
          curve: AppAnimationCurve.entrance,
          builder: (context, animatedValue, child) {
            return FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$animatedValue$suffix',
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isHighlighted
                      ? colorScheme.primary
                      : colorScheme.onSurface,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 4),
        Text(title, textAlign: TextAlign.center, style: textTheme.bodySmall),
      ],
    );
  }
}
