import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../model/settings_item.dart';

class SettingsSection extends StatelessWidget {
  const SettingsSection({super.key, required this.items, this.title});

  final String? title;
  final List<SettingsItem> items;

  final double _radius = 16;
  final double _sectionSpacing = 12;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (title != null) ...[
          _buildTitle(context),
          SizedBox(height: _sectionSpacing),
        ],
        _buildCard(context),
      ],
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      title!,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: Theme.of(context).colorScheme.primary,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildCard(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.onSurface.withValues(alpha: 0.055),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.25)),
      ),
      child: _buildItems(),
    );
  }

  Widget _buildItems() {
    return ListView.separated(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (context, index) {
        return const Divider(height: 1, indent: 16, endIndent: 16);
      },
      itemBuilder: (context, index) {
        return _SettingsTile(item: items[index]);
      },
    );
  }
}

// Tek bir ayar seçeneği

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({required this.item});

  final SettingsItem item;

  final double _iconSize = 22;
  final double _iconContainerSize = 40;
  final double _iconRadius = 10;

  @override
  Widget build(BuildContext context) {
    return ScaleTapAnimation(
      pressedScale: 0.97,
      child: ListTile(
        onTap: item.onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        leading: _buildLeading(context),
        title: _buildTitle(context),
        subtitle: _buildSubtitle(context),
        trailing: _buildTrailing(context),
      ),
    );
  }

  Widget _buildLeading(BuildContext context) {
    final Color color = _getItemColor(context);

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Container(
      width: _iconContainerSize,
      height: _iconContainerSize,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(_iconRadius),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: animationsDisabled ? 1.0 : 0.75, end: 1.0),
        duration: animationsDisabled
            ? Duration.zero
            : AppAnimationDuration.slow,
        curve: AppAnimationCurve.softBounce,
        builder: (context, scale, child) {
          return Transform.scale(scale: scale, child: child);
        },
        child: Icon(item.icon, color: color, size: _iconSize),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Text(
      item.title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: item.isDestructive ? colorScheme.error : colorScheme.onSurface,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget? _buildSubtitle(BuildContext context) {
    final String? description = item.description;

    if (description == null || description.isEmpty) {
      return null;
    }

    return Text(description, style: Theme.of(context).textTheme.bodySmall);
  }

  Widget _buildTrailing(BuildContext context) {
    final String? value = item.value;

    final theme = Theme.of(context);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (value != null && value.isNotEmpty) ...[
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppAnimationDuration.normal,
            switchInCurve: AppAnimationCurve.entrance,
            switchOutCurve: AppAnimationCurve.exit,
            layoutBuilder: (currentChild, previousChildren) {
              return Stack(
                alignment: Alignment.centerRight,
                children: [
                  ...previousChildren,
                  if (currentChild != null) currentChild,
                ],
              );
            },
            child: Text(
              value,
              key: ValueKey(value),
              style: theme.textTheme.bodySmall,
            ),
          ),
          const SizedBox(width: 6),
        ],
        Icon(
          Icons.chevron_right,
          size: 20,
          color: item.isDestructive
              ? theme.colorScheme.error
              : theme.colorScheme.onSurfaceVariant,
        ),
      ],
    );
  }

  Color _getItemColor(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (item.isDestructive) {
      return colorScheme.error;
    }

    return colorScheme.primary;
  }
}
