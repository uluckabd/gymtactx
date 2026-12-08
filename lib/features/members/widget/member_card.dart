import 'package:flutter/material.dart';
import 'package:gymtactx/features/members/model/gym_member.dart';
import 'package:gymtactx/features/members/model/membership_status_extension.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/widgets/app_profile_avatar.dart';

class MemberCard extends StatelessWidget {
  const MemberCard({super.key, required this.member, this.onTap});

  static const _strings = AppStrings();

  final GymMember member;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              _buildHeader(context),

              const SizedBox(height: 12),

              const Divider(),

              const SizedBox(height: 8),

              _buildMembershipInformation(context),

              const SizedBox(height: 10),

              _buildLastVisit(context),

              const SizedBox(height: 10),

              _buildAccountStatus(context),
            ],
          ),
        ),
      ),
    );
  }

  // Üye başlığı

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        _buildAvatar(context),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(member.fullName, style: theme.textTheme.titleMedium),

              const SizedBox(height: 4),

              Text(member.id, style: theme.textTheme.bodySmall),

              const SizedBox(height: 6),

              _buildMembershipStatus(context),
            ],
          ),
        ),

        Icon(Icons.chevron_right, color: theme.colorScheme.primary),
      ],
    );
  }

  // Ortak profil avatarı

  Widget _buildAvatar(BuildContext context) {
    final theme = Theme.of(context);

    final firstInitial = member.firstName.isNotEmpty ? member.firstName[0] : '';

    final lastInitial = member.lastName.isNotEmpty ? member.lastName[0] : '';

    final initials = '$firstInitial$lastInitial'.toUpperCase();

    return AppProfileAvatar(
      size: 48,
      child: Text(
        initials,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  // Üyelik durumu

  Widget _buildMembershipStatus(BuildContext context) {
    final theme = Theme.of(context);
    final status = member.membership.status;
    final color = status.getColor(theme);

    return Row(
      children: [
        Icon(Icons.circle, size: 7, color: color),

        const SizedBox(width: 6),

        Text(
          status.title,
          style: theme.textTheme.labelSmall?.copyWith(color: color),
        ),
      ],
    );
  }

  // Program ve kalan üyelik süresi

  Widget _buildMembershipInformation(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildInformationItem(
            context,
            icon: Icons.fitness_center_outlined,
            text: member.hasTrainingProgram
                ? _strings.memberProgramAssigned
                : _strings.memberNoProgram,
          ),
        ),

        const SizedBox(width: 8),

        _buildInformationItem(
          context,
          icon: Icons.calendar_month_outlined,
          text: member.isActive
              ? _strings.memberRemainingDays(member.remainingDays)
              : member.membership.status.title,
          color: _getRemainingDaysColor(context),
        ),
      ],
    );
  }

  Color _getRemainingDaysColor(BuildContext context) {
    final theme = Theme.of(context);

    if (member.isExpiringSoon) {
      return theme.colorScheme.tertiary;
    }

    return member.membership.status.getColor(theme);
  }

  // Son ziyaret tarihi

  Widget _buildLastVisit(BuildContext context) {
    final lastVisit = member.lastVisitAt;

    final text = lastVisit == null
        ? _strings.memberNoVisit
        : '${_strings.memberLastVisit}: '
              '${MaterialLocalizations.of(context).formatShortDate(lastVisit)}';

    return _buildInformationItem(
      context,
      icon: Icons.schedule_outlined,
      text: text,
    );
  }

  // Hesap eşleştirme durumu

  Widget _buildAccountStatus(BuildContext context) {
    final theme = Theme.of(context);

    return _buildInformationItem(
      context,
      icon: member.isAccountLinked ? Icons.link : Icons.link_off,
      text: member.isAccountLinked
          ? _strings.memberAccountLinked
          : _strings.memberAccountNotLinked,
      color: member.isAccountLinked
          ? theme.colorScheme.primary
          : theme.colorScheme.onSurfaceVariant,
    );
  }

  // Ortak bilgi satırı

  Widget _buildInformationItem(
    BuildContext context, {
    required IconData icon,
    required String text,
    Color? color,
  }) {
    final theme = Theme.of(context);

    final effectiveColor = color ?? theme.colorScheme.onSurfaceVariant;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: effectiveColor),

        const SizedBox(width: 6),

        Flexible(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(color: effectiveColor),
          ),
        ),
      ],
    );
  }
}
