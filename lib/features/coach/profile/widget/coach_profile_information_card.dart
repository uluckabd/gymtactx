import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/profile/model/coach_profile.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CoachProfileInformationCard extends StatelessWidget {
  const CoachProfileInformationCard({
    super.key,
    required this.profile,
    this.onEditPressed,
  });

  static const _strings = AppStrings();

  static const double _padding = 20;
  static const double _avatarRadius = 46;

  final CoachProfile profile;
  final VoidCallback? onEditPressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          children: [
            _buildAvatar(context),
            const SizedBox(height: 16),
            _buildPersonalInformation(context),
            const SizedBox(height: 20),
            _buildEditButton(),
          ],
        ),
      ),
    );
  }

  // Profil fotoğrafı

  Widget _buildAvatar(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final imageUrl = profile.profileImageUrl;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.primary, width: 2),
      ),
      child: CircleAvatar(
        radius: _avatarRadius,
        backgroundColor: colors.primary.withValues(alpha: 0.10),
        foregroundImage: imageUrl != null && imageUrl.isNotEmpty
            ? NetworkImage(imageUrl)
            : null,
        child: Icon(LucideIcons.userRound, size: 48, color: colors.primary),
      ),
    );
  }

  // Kişisel bilgiler

  Widget _buildPersonalInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        Text(
          profile.fullName,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            _strings.coachProfileRole,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          profile.email,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
      ],
    );
  }

  // Profil düzenleme butonu

  Widget _buildEditButton() {
    return SizedBox(
      width: double.infinity,
      height: 44,
      child: OutlinedButton.icon(
        onPressed: onEditPressed,
        icon: const Icon(LucideIcons.pencil, size: 18),
        label: Text(_strings.coachEditProfile),
      ),
    );
  }
}
