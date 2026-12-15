import 'package:gymtactx/features/social/view/social_hub_page.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:flutter/material.dart';
import 'package:gymtactx/features/notifications/view/notification_settings_page.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/app_page_transition.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../controller/notification_controller.dart';
import '../model/app_notification.dart';
import '../widget/notification_filter_bar.dart';
import '../widget/notification_item.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key, this.onNotificationSelected});

  final ValueChanged<AppNotification>? onNotificationSelected;

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  final AppStrings _strings = const AppStrings();

  final NotificationController _controller = AppSession.shared.notifications;

  final double _padding = 16;
  final double _itemSpacing = 12;
  final double _sectionSpacing = 24;

  final _selectedFilter = ValueNotifier<NotificationFilter>(
    NotificationFilter.all,
  );
  late final ValueNotifier<int> _unreadCount;
  late final ValueNotifier<_NotificationSnapshot> _snapshot;

  @override
  void initState() {
    super.initState();
    _unreadCount = ValueNotifier<int>(_controller.unreadCount);
    _snapshot = ValueNotifier<_NotificationSnapshot>(_createSnapshot());
    _controller.addListener(_handleControllerChanged);
  }

  _NotificationSnapshot _createSnapshot() {
    return _NotificationSnapshot(
      filter: _selectedFilter.value,
      day: DateUtils.dateOnly(DateTime.now()),
      notifications: _controller.getFilteredNotifications(
        _selectedFilter.value,
      ),
    );
  }

  void _handleControllerChanged() {
    _unreadCount.value = _controller.unreadCount;
    _refreshNotifications();
  }

  void _refreshNotifications() {
    final current = _snapshot.value;
    final filter = _selectedFilter.value;
    final day = DateUtils.dateOnly(DateTime.now());
    final notifications = _controller.getFilteredNotifications(filter);

    if (current.filter == filter &&
        current.day == day &&
        current.hasSameNotifications(notifications)) {
      return;
    }

    _snapshot.value = _NotificationSnapshot(
      filter: filter,
      day: day,
      notifications: notifications,
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_handleControllerChanged);
    _selectedFilter.dispose();
    _unreadCount.dispose();
    _snapshot.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SafeArea(child: _buildBody()),
    );
  }

  // AppBar

  AppBar _buildAppBar() {
    final theme = Theme.of(context);

    return AppBar(
      title: Text(_strings.notifications),
      actions: [
        const SocialShortcut(SocialArea.hub, iconOnly: true),
        ScaleTapAnimation(
          pressedScale: 0.90,
          child: IconButton(
            onPressed: _openSettings,
            tooltip: _strings.notificationSettings,
            icon: Icon(
              Icons.settings_outlined,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  // Ana ekran

  Widget _buildBody() {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: EdgeInsets.all(_padding),
          sliver: SliverToBoxAdapter(
            child: FadeSlideAnimation(
              child: ValueListenableBuilder<int>(
                valueListenable: _unreadCount,
                builder: (context, count, child) => _buildHeader(count),
              ),
            ),
          ),
        ),

        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: _padding),
          sliver: SliverToBoxAdapter(
            child: FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval,
              child: ValueListenableBuilder<NotificationFilter>(
                valueListenable: _selectedFilter,
                builder: (context, filter, child) => NotificationFilterBar(
                  selectedFilter: filter,
                  onFilterChanged: _handleFilterChanged,
                ),
              ),
            ),
          ),
        ),

        SliverToBoxAdapter(child: SizedBox(height: _sectionSpacing)),

        ValueListenableBuilder<_NotificationSnapshot>(
          valueListenable: _snapshot,
          builder: (context, snapshot, child) {
            if (snapshot.notifications.isEmpty) {
              return SliverFillRemaining(
                hasScrollBody: false,
                child: FadeSlideAnimation(
                  key: ValueKey(snapshot.filter),
                  child: _buildEmptyState(snapshot.filter),
                ),
              );
            }

            return SliverMainAxisGroup(
              slivers: _buildNotificationSections(snapshot),
            );
          },
        ),

        SliverToBoxAdapter(child: SizedBox(height: _padding)),
      ],
    );
  }

  // Başlık ve okunmamış bildirim sayısı

  Widget _buildHeader(int unreadCount) {
    final theme = Theme.of(context);
    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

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
              child: TweenAnimationBuilder<int>(
                tween: IntTween(begin: unreadCount, end: unreadCount),
                duration: areAnimationsDisabled
                    ? Duration.zero
                    : AppAnimationDuration.slow,
                curve: AppAnimationCurve.entrance,
                builder: (context, count, child) {
                  return Text(
                    _strings.unreadNotificationTotal(count),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  );
                },
              ),
            ),
            ScaleTapAnimation(
              pressedScale: 0.94,
              isEnabled: (unreadCount > 0),
              child: TextButton(
                onPressed: (unreadCount > 0) ? _controller.markAllAsRead : null,
                child: AnimatedDefaultTextStyle(
                  duration: areAnimationsDisabled
                      ? Duration.zero
                      : AppAnimationDuration.normal,
                  style: (theme.textTheme.labelSmall ?? const TextStyle())
                      .copyWith(
                        color: (unreadCount > 0)
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                  child: Text(_strings.markAllAsRead),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Bildirimleri tarihlerine göre gruplandırma

  List<Widget> _buildNotificationSections(_NotificationSnapshot snapshot) {
    return [
      if (snapshot.today.notifications.isNotEmpty)
        ..._buildSection(
          _NotificationSection.today,
          _strings.today,
          snapshot.today,
        ),
      if (snapshot.yesterday.notifications.isNotEmpty)
        ..._buildSection(
          _NotificationSection.yesterday,
          _strings.notificationYesterday,
          snapshot.yesterday,
        ),
      if (snapshot.older.notifications.isNotEmpty)
        ..._buildSection(
          _NotificationSection.older,
          _strings.olderNotifications,
          snapshot.older,
        ),
    ];
  }

  // Bildirim grubu

  List<Widget> _buildSection(
    _NotificationSection section,
    String title,
    _NotificationGroup group,
  ) {
    final theme = Theme.of(context);
    final notifications = group.notifications;

    return [
      SliverPadding(
        key: ValueKey('header_${section.name}'),
        padding: EdgeInsets.only(
          left: _padding,
          right: _padding,
          bottom: _itemSpacing,
        ),
        sliver: SliverToBoxAdapter(
          child: FadeSlideAnimation(
            child: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),

      SliverPadding(
        key: ValueKey('section_${section.name}'),
        padding: EdgeInsets.symmetric(horizontal: _padding),
        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final notification = notifications[index];

              return FadeSlideAnimation(
                key: ValueKey(notification.id),
                delay:
                    AppAnimationDuration.staggerInterval *
                    (index > 3 ? 3 : index),
                child: Padding(
                  padding: EdgeInsets.only(
                    bottom: index == notifications.length - 1
                        ? 0
                        : _itemSpacing,
                  ),
                  child: ScaleTapAnimation(
                    pressedScale: 0.97,
                    child: NotificationItem(
                      notification: notification,
                      onTap: () {
                        _handleNotificationTap(notification);
                      },
                    ),
                  ),
                ),
              );
            },
            childCount: notifications.length,
            findChildIndexCallback: (key) => group.indices[key],
          ),
        ),
      ),

      SliverToBoxAdapter(
        key: ValueKey('spacing_${section.name}'),
        child: SizedBox(height: _sectionSpacing),
      ),
    ];
  }

  // Boş bildirim ekranı

  Widget _buildEmptyState(NotificationFilter filter) {
    final theme = Theme.of(context);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(_padding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(
                begin: areAnimationsDisabled ? 1.0 : 0.65,
                end: 1.0,
              ),
              duration: areAnimationsDisabled
                  ? Duration.zero
                  : AppAnimationDuration.slow,
              curve: AppAnimationCurve.softBounce,
              builder: (context, scale, child) {
                return Transform.scale(scale: scale, child: child);
              },
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  filter == NotificationFilter.unread
                      ? Icons.done_all_rounded
                      : Icons.notifications_none_rounded,
                  size: 40,
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _getEmptyStateMessage(filter),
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

  String _getEmptyStateMessage(NotificationFilter filter) {
    switch (filter) {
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
    if (_selectedFilter.value == filter) return;
    _selectedFilter.value = filter;
    _refreshNotifications();
  }

  // Bildirime tıklama

  void _handleNotificationTap(AppNotification notification) {
    _controller.markAsRead(notification.id);
    if (notification.id.startsWith('social:')) {
      openSocial(context, socialNotificationArea(notification.id));
      return;
    }

    widget.onNotificationSelected?.call(notification);
  }

  // Bildirim ayarları

  void _openSettings() {
    Navigator.of(context).push<void>(
      AppPageTransition<void>(page: const NotificationSettingsPage()),
    );
  }
}

// Filtrelenmiş bildirimlerin değişmez anlık görüntüsü.
class _NotificationSnapshot {
  _NotificationSnapshot({
    required this.filter,
    required this.day,
    required List<AppNotification> notifications,
  }) : notifications = List<AppNotification>.unmodifiable(notifications) {
    final yesterdayDate = DateTime(day.year, day.month, day.day - 1);
    final todayItems = <AppNotification>[];
    final yesterdayItems = <AppNotification>[];
    final olderItems = <AppNotification>[];

    for (final notification in this.notifications) {
      final date = notification.createdAt.toLocal();
      if (!date.isBefore(day)) {
        todayItems.add(notification);
      } else if (!date.isBefore(yesterdayDate)) {
        yesterdayItems.add(notification);
      } else {
        olderItems.add(notification);
      }
    }

    today = _NotificationGroup(todayItems);
    yesterday = _NotificationGroup(yesterdayItems);
    older = _NotificationGroup(olderItems);
  }

  final NotificationFilter filter;
  final DateTime day;
  final List<AppNotification> notifications;
  late final _NotificationGroup today;
  late final _NotificationGroup yesterday;
  late final _NotificationGroup older;

  bool hasSameNotifications(List<AppNotification> other) {
    if (notifications.length != other.length) return false;
    for (int index = 0; index < other.length; index++) {
      if (!identical(notifications[index], other[index])) return false;
    }
    return true;
  }
}

enum _NotificationSection { today, yesterday, older }

class _NotificationGroup {
  _NotificationGroup(List<AppNotification> items)
    : notifications = List<AppNotification>.unmodifiable(items),
      indices = Map<Key, int>.unmodifiable({
        for (int index = 0; index < items.length; index++)
          ValueKey(items[index].id): index,
      });

  final List<AppNotification> notifications;
  final Map<Key, int> indices;
}
