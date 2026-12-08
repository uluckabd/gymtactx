import 'package:flutter/material.dart';
import 'package:gymtactx/features/members/model/gym_membership.dart';
import 'package:gymtactx/features/members/model/membership_status_extension.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class MemberMembershipCard extends StatelessWidget {
  const MemberMembershipCard({super.key, required this.membership});

  static const _strings = AppStrings();

  final GymMembership membership;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final localizations = MaterialLocalizations.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  color: theme.colorScheme.primary,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Text(
                    _strings.memberMembershipInfo,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            _buildInformationRow(
              context,
              title: _strings.memberMembershipStart,
              value: localizations.formatShortDate(membership.startDate),
            ),

            const SizedBox(height: 12),

            _buildInformationRow(
              context,
              title: _strings.memberMembershipEnd,
              value: localizations.formatShortDate(membership.endDate),
            ),

            const SizedBox(height: 12),

            _buildInformationRow(
              context,
              title: _strings.memberMembershipDuration,
              value: _strings.memberDurationMonths(membership.durationMonths),
            ),

            const SizedBox(height: 12),

            const Divider(),

            const SizedBox(height: 12),

            Text(
              _strings.memberMembershipRemaining,
              style: theme.textTheme.bodySmall,
            ),

            const SizedBox(height: 8),

            Text(
              membership.isActive
                  ? _strings.memberRemainingDays(membership.remainingDays)
                  : membership.status.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: membership.isExpiringSoon
                    ? theme.colorScheme.tertiary
                    : membership.status.getColor(theme),
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInformationRow(
    BuildContext context, {
    required String title,
    required String value,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(child: Text(title, style: theme.textTheme.bodyMedium)),

        const SizedBox(width: 8),

        Text(value, style: theme.textTheme.titleSmall),
      ],
    );
  }
}
