import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../model/gym_feedback.dart';

class GymFeedbackItem extends StatelessWidget {
  const GymFeedbackItem({
    super.key,
    required this.feedback,
    this.showDescription = false,
  });

  final GymFeedback feedback;
  final bool showDescription;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),

          if (showDescription) ...[
            const SizedBox(height: 12),
            Text(
              feedback.description,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ],

          if (feedback.managementResponse != null) ...[
            const SizedBox(height: 12),
            _buildManagementResponse(context),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                feedback.title,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                feedback.category.title,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatDate(feedback.createdAt),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        _buildStatus(context),
      ],
    );
  }

  Widget _buildStatus(BuildContext context) {
    final theme = Theme.of(context);
    final Color color = _getStatusColor(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(_statusIcon, color: color, size: 15),
          const SizedBox(width: 5),
          Text(
            feedback.status.title,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManagementResponse(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _strings.managementResponse,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            feedback.managementResponse!,
            style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
          ),
        ],
      ),
    );
  }

  IconData get _statusIcon {
    switch (feedback.status) {
      case GymFeedbackStatus.pending:
        return Icons.schedule_rounded;

      case GymFeedbackStatus.inReview:
        return Icons.search_rounded;

      case GymFeedbackStatus.resolved:
        return Icons.check_circle_outline_rounded;

      case GymFeedbackStatus.rejected:
        return Icons.cancel_outlined;
    }
  }

  Color _getStatusColor(BuildContext context) {
    final theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;

    switch (feedback.status) {
      case GymFeedbackStatus.pending:
        return isDark ? Colors.amber : Colors.orange.shade900;

      case GymFeedbackStatus.inReview:
        return isDark ? Colors.lightBlue : Colors.blue.shade800;

      case GymFeedbackStatus.resolved:
        return isDark ? Colors.lightGreen : Colors.green.shade800;

      case GymFeedbackStatus.rejected:
        return theme.colorScheme.error;
    }
  }

  String _formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');

    final String month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }
}
