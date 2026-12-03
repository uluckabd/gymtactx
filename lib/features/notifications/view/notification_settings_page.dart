import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../controller/notification_controller.dart';
import '../model/notification_preferences.dart';

class NotificationSettingsPage extends StatelessWidget {
  const NotificationSettingsPage({super.key});

  final AppStrings _strings = const AppStrings();

  static final NotificationController _controller =
      NotificationController.instance;

  final double _padding = 16;
  final double _itemSpacing = 12;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_strings.notificationSettings),
        centerTitle: true,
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
          sliver: SliverToBoxAdapter(child: _buildHeader(context)),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: _padding),
          sliver: SliverToBoxAdapter(
            child: _buildSettings(context, preferences),
          ),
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
    return Column(
      children: [
        _buildSettingItem(
          context,
          icon: Icons.campaign_outlined,
          title: _strings.gymAnnouncementNotifications,
          description: _strings.gymAnnouncementNotificationDescription,
          value: preferences.gymAnnouncements,
          onChanged: (value) {
            _controller.updatePreferences(
              preferences.copyWith(gymAnnouncements: value),
            );
          },
        ),
        SizedBox(height: _itemSpacing),

        _buildSettingItem(
          context,
          icon: Icons.fitness_center_rounded,
          title: _strings.workoutReminders,
          description: _strings.workoutNotificationDescription,
          value: preferences.workoutReminders,
          onChanged: (value) {
            _controller.updatePreferences(
              preferences.copyWith(workoutReminders: value),
            );
          },
        ),
        SizedBox(height: _itemSpacing),

        _buildSettingItem(
          context,
          icon: Icons.calendar_month_outlined,
          title: _strings.membershipReminders,
          description: _strings.membershipNotificationDescription,
          value: preferences.membershipReminders,
          onChanged: (value) {
            _controller.updatePreferences(
              preferences.copyWith(membershipReminders: value),
            );
          },
        ),
        SizedBox(height: _itemSpacing),

        _buildSettingItem(
          context,
          icon: Icons.emoji_events_outlined,
          title: _strings.personalRecordNotifications,
          description: _strings.personalRecordNotificationDescription,
          value: preferences.personalRecords,
          onChanged: (value) {
            _controller.updatePreferences(
              preferences.copyWith(personalRecords: value),
            );
          },
        ),
        SizedBox(height: _itemSpacing),

        _buildSettingItem(
          context,
          icon: Icons.auto_awesome_outlined,
          title: _strings.aiAnalysisNotifications,
          description: _strings.aiNotificationDescription,
          value: preferences.aiAnalysis,
          onChanged: (value) {
            _controller.updatePreferences(
              preferences.copyWith(aiAnalysis: value),
            );
          },
        ),
        SizedBox(height: _itemSpacing),

        _buildSettingItem(
          context,
          icon: Icons.build_outlined,
          title: _strings.gymFeedbackNotifications,
          description: _strings.feedbackNotificationDescription,
          value: preferences.gymFeedback,
          onChanged: (value) {
            _controller.updatePreferences(
              preferences.copyWith(gymFeedback: value),
            );
          },
        ),
        SizedBox(height: _itemSpacing),

        _buildSettingItem(
          context,
          icon: Icons.local_offer_outlined,
          title: _strings.campaignNotifications,
          description: _strings.campaignNotificationDescription,
          value: preferences.campaigns,
          onChanged: (value) {
            _controller.updatePreferences(
              preferences.copyWith(campaigns: value),
            );
          },
        ),
      ],
    );
  }

  // Bildirim ayarı kartı

  Widget _buildSettingItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: SwitchListTile(
        contentPadding: const EdgeInsets.all(14),
        value: value,
        onChanged: onChanged,
        secondary: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, size: 23, color: theme.colorScheme.primary),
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
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ),
      ),
    );
  }
}
