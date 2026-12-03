import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../controller/notification_controller.dart';

class NotificationBell extends StatelessWidget {
  const NotificationBell({super.key, required this.onTap});

  final VoidCallback? onTap;

  final AppStrings _strings = const AppStrings();

  static final NotificationController _controller =
      NotificationController.instance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, child) {
        final int unreadCount = _controller.unreadCount;

        return IconButton(
          onPressed: onTap,
          tooltip: _strings.notifications,
          icon: Badge(
            isLabelVisible: unreadCount > 0,
            backgroundColor: theme.colorScheme.primary,
            textColor: theme.colorScheme.onPrimary,
            label: Text(unreadCount > 99 ? '99+' : '$unreadCount'),
            child: Icon(
              Icons.notifications_none_rounded,
              color: theme.colorScheme.primary,
              size: 26,
            ),
          ),
        );
      },
    );
  }
}
