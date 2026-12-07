import 'package:flutter/material.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class CoachGymInfoCard extends StatelessWidget {
  const CoachGymInfoCard({
    super.key,
    required this.gymName,
    required this.isOpen,
    required this.workingHours,
    this.onStatusTap,
    this.onWorkingHoursTap,
  });

  static const _strings = AppStrings();

  final String gymName;
  final bool isOpen;
  final String workingHours;

  final VoidCallback? onStatusTap;
  final VoidCallback? onWorkingHoursTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGymHeader(context),

            const SizedBox(height: 12),

            const Divider(),

            const SizedBox(height: 8),

            _buildWorkingHours(context),

            const SizedBox(height: 16),

            _buildStatusButton(context),
          ],
        ),
      ),
    );
  }

  Widget _buildGymHeader(BuildContext context) {
    final theme = Theme.of(context);

    final statusColor = isOpen
        ? theme.colorScheme.primary
        : theme.colorScheme.error;

    return Row(
      children: [
        Icon(
          Icons.business_outlined,
          size: 36,
          color: theme.colorScheme.primary,
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(gymName, style: theme.textTheme.titleMedium),

              const SizedBox(height: 6),

              Row(
                children: [
                  Icon(Icons.circle, size: 8, color: statusColor),

                  const SizedBox(width: 6),

                  Text(
                    isOpen ? _strings.gymOpenStatus : _strings.gymClosedStatus,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: statusColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildWorkingHours(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(Icons.schedule_outlined, color: theme.colorScheme.primary),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _strings.gymWorkingHoursToday,
                style: theme.textTheme.bodySmall,
              ),

              const SizedBox(height: 4),

              Text(workingHours, style: theme.textTheme.titleMedium),
            ],
          ),
        ),

        IconButton(
          onPressed: onWorkingHoursTap,
          icon: const Icon(Icons.edit_outlined),
        ),
      ],
    );
  }

  Widget _buildStatusButton(BuildContext context) {
    final theme = Theme.of(context);

    final color = isOpen ? theme.colorScheme.error : theme.colorScheme.primary;

    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: onStatusTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color),
        ),
        icon: const Icon(Icons.power_settings_new),
        label: Text(isOpen ? _strings.gymCloseAction : _strings.gymOpenAction),
      ),
    );
  }
}
