import 'package:flutter/material.dart';
import 'package:gymtactx/features/explore/model/gym_announcement.dart';
import 'package:gymtactx/features/announcements/model/announcement_status.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class GymAnnouncementCard extends StatelessWidget {
  const GymAnnouncementCard({
    super.key,
    required this.announcement,
    this.showStatus = false,
    this.trailing,
  });

  static const _strings = AppStrings();

  final GymAnnouncement announcement;
  final bool showStatus;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),

            const SizedBox(height: 12),

            Text(announcement.content, style: theme.textTheme.bodyMedium),

            const SizedBox(height: 12),

            const Divider(),

            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.campaign_outlined,
          color: theme.colorScheme.primary,
          size: 28,
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Text(announcement.title, style: theme.textTheme.titleSmall),
        ),

        if (trailing != null) trailing!,
      ],
    );
  }

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(_formatDate(context), style: theme.textTheme.bodySmall),
        ),

        if (showStatus) _buildStatus(context),
      ],
    );
  }

  Widget _buildStatus(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getStatusColor(theme);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 7, color: color),

        const SizedBox(width: 6),

        Text(
          _getStatusLabel(),
          style: theme.textTheme.labelSmall?.copyWith(color: color),
        ),
      ],
    );
  }

  String _getStatusLabel() {
    switch (announcement.status) {
      case AnnouncementStatus.published:
        return _strings.announcementPublished;

      case AnnouncementStatus.draft:
        return _strings.announcementDraft;

      case AnnouncementStatus.archived:
        return _strings.announcementArchived;
    }
  }

  Color _getStatusColor(ThemeData theme) {
    switch (announcement.status) {
      case AnnouncementStatus.published:
        return theme.colorScheme.primary;

      case AnnouncementStatus.draft:
        return theme.colorScheme.tertiary;

      case AnnouncementStatus.archived:
        return theme.colorScheme.onSurfaceVariant;
    }
  }

  String _formatDate(BuildContext context) {
    final date = announcement.isPublished
        ? announcement.publishedAt
        : announcement.createdAt ?? announcement.publishedAt;
    final localizations = MaterialLocalizations.of(context);

    final formattedDate = localizations.formatShortDate(date);

    final formattedTime = localizations.formatTimeOfDay(
      TimeOfDay.fromDateTime(date),
      alwaysUse24HourFormat: true,
    );

    return '$formattedDate · $formattedTime';
  }
}
