import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../controller/notification_controller.dart';

class NotificationFilterBar extends StatelessWidget {
  const NotificationFilterBar({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
  });

  final NotificationFilter selectedFilter;
  final ValueChanged<NotificationFilter> onFilterChanged;

  final AppStrings _strings = const AppStrings();

  final double _height = 42;
  final double _spacing = 8;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: NotificationFilter.values.length,
        separatorBuilder: (context, index) {
          return SizedBox(width: _spacing);
        },
        itemBuilder: (context, index) {
          final NotificationFilter filter = NotificationFilter.values[index];

          return _buildFilterItem(context, filter);
        },
      ),
    );
  }

  Widget _buildFilterItem(BuildContext context, NotificationFilter filter) {
    final theme = Theme.of(context);

    final bool isSelected = selectedFilter == filter;

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return ScaleTapAnimation(
      pressedScale: 0.94,
      child: ChoiceChip(
        label: AnimatedDefaultTextStyle(
          duration: areAnimationsDisabled
              ? Duration.zero
              : AppAnimationDuration.normal,
          curve: AppAnimationCurve.smooth,
          style: (theme.textTheme.labelMedium ?? const TextStyle()).copyWith(
            color: isSelected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
          child: Text(_getFilterTitle(filter)),
        ),
        selected: isSelected,
        showCheckmark: false,
        selectedColor: theme.colorScheme.primary,
        backgroundColor: theme.colorScheme.surface,
        chipAnimationStyle: ChipAnimationStyle(
          selectAnimation: AnimationStyle(
            duration: areAnimationsDisabled
                ? Duration.zero
                : AppAnimationDuration.navigation,
            curve: AppAnimationCurve.smooth,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.outline,
        ),
        onSelected: (_) {
          if (isSelected) return;

          onFilterChanged(filter);
        },
      ),
    );
  }

  String _getFilterTitle(NotificationFilter filter) {
    switch (filter) {
      case NotificationFilter.all:
        return _strings.filterAll;

      case NotificationFilter.unread:
        return _strings.unread;

      case NotificationFilter.gym:
        return _strings.gymNotifications;

      case NotificationFilter.personal:
        return _strings.personalNotifications;
    }
  }
}
