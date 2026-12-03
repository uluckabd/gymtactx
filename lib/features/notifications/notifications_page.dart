import 'package:flutter/material.dart';
import 'package:gymtactx/features/notifications/view/notification_settings_page.dart';

import '../../product/language/app_strings.dart';
import 'controller/notification_controller.dart';
import 'model/app_notification.dart';
import 'widget/notification_filter.dart';
import 'widget/notification_item.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, this.onNotificationSelected});

  final ValueChanged<AppNotification>? onNotificationSelected;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final AppStrings _strings = const AppStrings();

  final NotificationController _controller = NotificationController.instance;

  final double _padding = 16;
  final double _itemSpacing = 12;
  final double _sectionSpacing = 24;

  NotificationFilter _selectedFilter = NotificationFilter.all;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, child) {
            return _buildBody();
          },
        ),
      ),
    );
  }

  // AppBar

  AppBar _buildAppBar() {
    final theme = Theme.of(context);

    return AppBar(
      title: Text(_strings.notifications),
      centerTitle: true,
      actions: [
        IconButton(
          onPressed: _openSettings,
          tooltip: _strings.notificationSettings,
          icon: Icon(Icons.settings_outlined, color: theme.colorScheme.primary),
        ),
      ],
    );
  }

  // Ana ekran

  Widget _buildBody() {
    final notifications = _controller.getFilteredNotifications(_selectedFilter);

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.all(_padding),
          sliver: SliverToBoxAdapter(child: _buildHeader()),
        ),

        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: _padding),
          sliver: SliverToBoxAdapter(
            child: NotificationFilterBar(
              selectedFilter: _selectedFilter,
              onFilterChanged: _handleFilterChanged,
            ),
          ),
        ),

        SliverToBoxAdapter(child: SizedBox(height: _sectionSpacing)),

        if (notifications.isEmpty)
          SliverFillRemaining(hasScrollBody: false, child: _buildEmptyState())
        else
          ..._buildNotificationSections(notifications),

        SliverToBoxAdapter(child: SizedBox(height: _padding)),
      ],
    );
  }

  // Başlık ve okunmamış bildirim sayısı

  Widget _buildHeader() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.notificationCenter,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                '${_controller.unreadCount} '
                '${_strings.unreadNotifications}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            TextButton(
              onPressed: _controller.hasUnreadNotifications
                  ? _controller.markAllAsRead
                  : null,
              child: Text(
                _strings.markAllAsRead,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: _controller.hasUnreadNotifications
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Bildirimleri tarihlerine göre gruplandırma

  List<Widget> _buildNotificationSections(List<AppNotification> notifications) {
    final DateTime now = DateTime.now();

    final DateTime today = DateTime(now.year, now.month, now.day);

    final DateTime yesterday = DateTime(now.year, now.month, now.day - 1);

    final List<AppNotification> todayNotifications = [];
    final List<AppNotification> yesterdayNotifications = [];
    final List<AppNotification> olderNotifications = [];

    for (final notification in notifications) {
      final DateTime date = notification.createdAt.toLocal();

      if (!date.isBefore(today)) {
        todayNotifications.add(notification);
      } else if (!date.isBefore(yesterday)) {
        yesterdayNotifications.add(notification);
      } else {
        olderNotifications.add(notification);
      }
    }

    return [
      if (todayNotifications.isNotEmpty)
        ..._buildSection(_strings.notificationToday, todayNotifications),

      if (yesterdayNotifications.isNotEmpty)
        ..._buildSection(
          _strings.notificationYesterday,
          yesterdayNotifications,
        ),

      if (olderNotifications.isNotEmpty)
        ..._buildSection(_strings.olderNotifications, olderNotifications),
    ];
  }

  // Bildirim grubu

  List<Widget> _buildSection(
    String title,
    List<AppNotification> notifications,
  ) {
    final theme = Theme.of(context);

    return [
      SliverPadding(
        padding: EdgeInsets.only(
          left: _padding,
          right: _padding,
          bottom: _itemSpacing,
        ),
        sliver: SliverToBoxAdapter(
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),

      SliverPadding(
        padding: EdgeInsets.symmetric(horizontal: _padding),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate((context, index) {
            final notification = notifications[index];

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == notifications.length - 1 ? 0 : _itemSpacing,
              ),
              child: NotificationItem(
                key: ValueKey(notification.id),
                notification: notification,
                onTap: () {
                  _handleNotificationTap(notification);
                },
              ),
            );
          }, childCount: notifications.length),
        ),
      ),

      SliverToBoxAdapter(child: SizedBox(height: _sectionSpacing)),
    ];
  }

  // Boş bildirim ekranı

  Widget _buildEmptyState() {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(_padding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _selectedFilter == NotificationFilter.unread
                    ? Icons.done_all_rounded
                    : Icons.notifications_none_rounded,
                size: 40,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _getEmptyStateMessage(),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getEmptyStateMessage() {
    switch (_selectedFilter) {
      case NotificationFilter.all:
        return _strings.noNotifications;

      case NotificationFilter.unread:
        return _strings.noUnreadNotifications;

      case NotificationFilter.gym:
      case NotificationFilter.personal:
        return _strings.noFilteredNotifications;
    }
  }

  // Filtre değiştirme

  void _handleFilterChanged(NotificationFilter filter) {
    if (_selectedFilter == filter) {
      return;
    }

    setState(() {
      _selectedFilter = filter;
    });
  }

  // Bildirime tıklama

  void _handleNotificationTap(AppNotification notification) {
    _controller.markAsRead(notification.id);

    widget.onNotificationSelected?.call(notification);
  }

  // Bildirim ayarları

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const NotificationSettingsPage(),
      ),
    );
  }
}
