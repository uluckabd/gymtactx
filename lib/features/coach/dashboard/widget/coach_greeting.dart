import 'package:flutter/material.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class CoachGreeting extends StatelessWidget {
  const CoachGreeting({
    super.key,
    required this.coachName,
    required this.date,
    required this.profileAvatar,
  });

  final String coachName;
  final DateTime date;
  final Widget profileAvatar;

  static const _strings = AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final displayName = coachName.trim().isEmpty
        ? _strings.coach
        : coachName.trim();

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_strings.homeDate(date), style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              Text(
                _strings.greetingFor(displayName),
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 6),
              Text(
                _strings.coachHomeMotivation,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.4),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        profileAvatar,
      ],
    );
  }
}
