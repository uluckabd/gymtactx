import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';

import '../../../product/language/app_strings.dart';
import '../controller/notification_controller.dart';
import '../model/notification_preferences.dart';

class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});

  final AppStrings _strings = const AppStrings();

  static final NotificationController _controller =
      AppSession.shared.notifications;

  final double _padding = 16;
  final double _itemSpacing = 12;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_strings.notificationSettings),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, child) {
            return _buildBody(context);
          },
        ),
      ),
    );
  }

  // Ana ekran

  Widget _buildBody(BuildContext context) {
    final preferences = _controller.preferences;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.all(_padding),
          sliver: SliverToBoxAdapter(
            child: FadeSlideAnimation(child: _buildHeader(context)),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: _padding),
          sliver: _buildSettings(context, preferences),
        ),
        SliverToBoxAdapter(child: SizedBox(height: _padding)),
      ],
    );
  }

  // Başlık

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.notificationSettings,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _strings.notificationSettingsDescription,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // Bildirim tercihleri

  Widget _buildSettings(
    BuildContext context,
    NotificationPreferences preferences,
  ) {
    final settings = [
      _NotificationSettingData(
        icon: Icons.campaign_outlined,
        title: _strings.gymAnnouncementNotifications,
        description: _strings.gymAnnouncementNotificationDescription,
        isEnabled: preferences.areGymAnnouncementsEnabled,
        onChanged: (value) {
          _controller.updatePreferences(
            _controller.preferences.copyWith(areGymAnnouncementsEnabled: value),
          );
        },
      ),
      _NotificationSettingData(
        icon: Icons.fitness_center_rounded,
        title: _strings.workoutReminders,
        description: _strings.workoutNotificationDescription,
        isEnabled: preferences.areWorkoutRemindersEnabled,
        onChanged: (value) {
          _controller.updatePreferences(
            _controller.preferences.copyWith(areWorkoutRemindersEnabled: value),
          );
        },
      ),
      _NotificationSettingData(
        icon: Icons.calendar_month_outlined,
        title: _strings.membershipReminders,
        description: _strings.membershipNotificationDescription,
        isEnabled: preferences.areMembershipRemindersEnabled,
        onChanged: (value) {
          _controller.updatePreferences(
            _controller.preferences.copyWith(areMembershipRemindersEnabled: value),
          );
        },
      ),
      _NotificationSettingData(
        icon: Icons.emoji_events_outlined,
        title: _strings.personalRecordNotifications,
        description: _strings.personalRecordNotificationDescription,
        isEnabled: preferences.arePersonalRecordNotificationsEnabled,
        onChanged: (value) {
          _controller.updatePreferences(
            _controller.preferences.copyWith(arePersonalRecordNotificationsEnabled: value),
          );
        },
      ),
      _NotificationSettingData(
        icon: Icons.auto_awesome_outlined,
        title: _strings.aiAnalysisNotifications,
        description: _strings.aiNotificationDescription,
        isEnabled: preferences.areAiAnalysisNotificationsEnabled,
        onChanged: (value) {
          _controller.updatePreferences(
            _controller.preferences.copyWith(areAiAnalysisNotificationsEnabled: value),
          );
        },
      ),
      _NotificationSettingData(
        icon: Icons.build_outlined,
        title: _strings.gymFeedbackNotifications,
        description: _strings.feedbackNotificationDescription,
        isEnabled: preferences.areGymFeedbackNotificationsEnabled,
        onChanged: (value) {
          _controller.updatePreferences(
            _controller.preferences.copyWith(areGymFeedbackNotificationsEnabled: value),
          );
        },
      ),
      _NotificationSettingData(
        icon: Icons.local_offer_outlined,
        title: _strings.campaignNotifications,
        description: _strings.campaignNotificationDescription,
        isEnabled: preferences.areCampaignNotificationsEnabled,
        onChanged: (value) {
          _controller.updatePreferences(
            _controller.preferences.copyWith(areCampaignNotificationsEnabled: value),
          );
        },
      ),
    ];

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final setting = settings[index];

        return FadeSlideAnimation(
          key: ValueKey(setting.title),
          delay: AppAnimationDuration.staggerInterval * (index > 3 ? 3 : index),
          child: Padding(
            padding: EdgeInsets.only(
              bottom: index == settings.length - 1 ? 0 : _itemSpacing,
            ),
            child: _buildSettingItem(
              context,
              icon: setting.icon,
              title: setting.title,
              description: setting.description,
              isEnabled: setting.isEnabled,
              onChanged: setting.onChanged,
            ),
          ),
        );
      }, childCount: settings.length),
    );
  }

  // Bildirim ayarı kartı

  Widget _buildSettingItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required bool isEnabled,
    required ValueChanged<bool> onChanged,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    final duration = areAnimationsDisabled
        ? Duration.zero
        : AppAnimationDuration.notification;

    return AnimatedContainer(
      duration: duration,
      curve: AppAnimationCurve.smooth,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isEnabled
              ? colorScheme.primary.withValues(alpha: 0.30)
              : colorScheme.outline,
        ),
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.all(14),
        value: isEnabled,
        onChanged: onChanged,
        secondary: AnimatedContainer(
          duration: duration,
          curve: AppAnimationCurve.smooth,
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isEnabled
                ? colorScheme.primary.withValues(alpha: 0.12)
                : colorScheme.onSurface.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
          ),
          child: AnimatedScale(
            scale: isEnabled ? 1.0 : 0.85,
            duration: duration,
            curve: AppAnimationCurve.smooth,
            child: Icon(
              icon,
              size: 23,
              color: isEnabled ? colorScheme.primary : colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        title: Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            description,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}

class _NotificationSettingData {
  const _NotificationSettingData({
    required this.icon,
    required this.title,
    required this.description,
    required this.isEnabled,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool isEnabled;
  final ValueChanged<bool> onChanged;
}
