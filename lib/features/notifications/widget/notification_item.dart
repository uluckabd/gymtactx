import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';

import '../../../product/language/app_strings.dart';
import '../model/app_notification.dart';
import '../model/notification_type.dart';

class NotificationItem extends StatelessWidget {
  const NotificationItem({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotification notification;
  final VoidCallback onTap;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return AnimatedContainer(
      duration: animationsDisabled
          ? Duration.zero
          : AppAnimationDuration.notification,
      curve: AppAnimationCurve.smooth,
      decoration: _buildDecoration(context).copyWith(
        color: notification.isRead
            ? theme.colorScheme.surface
            : theme.colorScheme.primary.withValues(alpha: 0.06),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIcon(context),
                const SizedBox(width: 12),
                Expanded(child: _buildContent(context)),
                _buildUnreadIndicator(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Kart tasarımı

  BoxDecoration _buildDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      border: Border.all(
        color: notification.isRead
            ? colorScheme.outline
            : colorScheme.primary.withValues(alpha: 0.30),
      ),
    );
  }

  // Bildirim ikonu

  Widget _buildIcon(BuildContext context) {
    final Color color = _getNotificationColor(context);

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: animationsDisabled ? 1.0 : 0.70, end: 1.0),
        duration: animationsDisabled
            ? Duration.zero
            : AppAnimationDuration.slow,
        curve: AppAnimationCurve.softBounce,
        builder: (context, scale, child) {
          return Transform.scale(scale: scale, child: child);
        },
        child: Icon(_notificationIcon, size: 23, color: color),
      ),
    );
  }
  // Bildirim içeriği

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedDefaultTextStyle(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.normal,
          curve: AppAnimationCurve.smooth,
          style: (theme.textTheme.titleSmall ?? const TextStyle()).copyWith(
            fontWeight: notification.isRead ? FontWeight.w500 : FontWeight.bold,
          ),
          child: Text(notification.title),
        ),
        const SizedBox(height: 6),
        Text(
          notification.message,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _formatNotificationTime(),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // Okunmamış bildirim göstergesi

  Widget _buildUnreadIndicator(BuildContext context) {
    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    final duration = animationsDisabled
        ? Duration.zero
        : AppAnimationDuration.notification;

    return AnimatedContainer(
      duration: duration,
      curve: AppAnimationCurve.smooth,
      width: notification.isRead ? 0 : 18,
      child: Align(
        alignment: Alignment.topRight,
        child: AnimatedScale(
          scale: notification.isRead ? 0.0 : 1.0,
          duration: duration,
          curve: AppAnimationCurve.smooth,
          child: AnimatedOpacity(
            opacity: notification.isRead ? 0.0 : 1.0,
            duration: duration,
            child: Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(top: 5),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Bildirim türüne göre ikon

  IconData get _notificationIcon {
    switch (notification.type) {
      case NotificationType.gymAnnouncement:
        return Icons.campaign_outlined;

      case NotificationType.workout:
        return Icons.fitness_center_rounded;

      case NotificationType.membership:
        return Icons.calendar_month_outlined;

      case NotificationType.personalRecord:
        return Icons.emoji_events_outlined;

      case NotificationType.aiAnalysis:
        return Icons.auto_awesome_outlined;

      case NotificationType.gymFeedback:
        return Icons.build_outlined;

      case NotificationType.campaign:
        return Icons.local_offer_outlined;

      case NotificationType.system:
        return Icons.info_outline;
    }
  }

  // Bildirim türüne göre renk

  Color _getNotificationColor(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool isDark = colorScheme.brightness == Brightness.dark;

    switch (notification.type) {
      case NotificationType.gymAnnouncement:
      case NotificationType.workout:
        return isDark ? Colors.blueAccent : Colors.blue.shade700;

      case NotificationType.membership:
      case NotificationType.personalRecord:
        return isDark ? Colors.amber : Colors.amber.shade900;

      case NotificationType.aiAnalysis:
        return isDark ? Colors.purpleAccent : Colors.purple.shade700;

      case NotificationType.gymFeedback:
        return colorScheme.primary;

      case NotificationType.campaign:
        return isDark ? Colors.orangeAccent : Colors.orange.shade900;

      case NotificationType.system:
        return colorScheme.onSurfaceVariant;
    }
  }

  // Bildirim zamanı

  String _formatNotificationTime() {
    final DateTime now = DateTime.now();

    final Duration difference = now.difference(notification.createdAt);

    if (difference.inMinutes < 1) {
      return _strings.notificationJustNow;
    }

    if (difference.inHours < 1) {
      return '${difference.inMinutes} ${_strings.minutesAgo}';
    }

    if (difference.inDays < 1) {
      return '${difference.inHours} ${_strings.hoursAgo}';
    }

    final DateTime date = notification.createdAt;

    return '${date.day} '
        '${_strings.monthNames[date.month - 1]} '
        '${date.year}';
  }
}
