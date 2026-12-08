import 'package:flutter/material.dart';
import 'package:gymtactx/features/members/model/gym_member.dart';
import 'package:gymtactx/features/members/model/membership_status_extension.dart';
import 'package:gymtactx/product/widgets/app_profile_avatar.dart';

class MemberDetailHeader extends StatelessWidget {
  const MemberDetailHeader({super.key, required this.member});

  final GymMember member;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final status = member.membership.status;
    final statusColor = status.getColor(theme);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: Column(
            children: [
              AppProfileAvatar(
                size: 80,
                child: Text(
                  _initials,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              Text(member.fullName, style: theme.textTheme.titleLarge),

              const SizedBox(height: 6),

              Text(member.id, style: theme.textTheme.bodySmall),

              const SizedBox(height: 12),

              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.circle, size: 8, color: statusColor),

                  const SizedBox(width: 6),

                  Text(
                    status.title,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String get _initials {
    final first = member.firstName.trim();
    final last = member.lastName.trim();

    return '${first.isEmpty ? '' : first[0]}'
            '${last.isEmpty ? '' : last[0]}'
        .toUpperCase();
  }
}
