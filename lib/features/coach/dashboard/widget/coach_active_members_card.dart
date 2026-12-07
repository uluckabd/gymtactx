import 'package:flutter/material.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';

class CoachActiveMembersCard extends StatelessWidget {
  const CoachActiveMembersCard({
    super.key,
    required this.memberCount,
    this.onTap,
  });

  final int memberCount;
  final VoidCallback? onTap;

  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _radius = 16;
  static const double _iconContainerSize = 48;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: BorderSide(color: theme.colorScheme.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: Row(
            children: [
              _buildIcon(context),
              const SizedBox(width: 12),
              Expanded(child: _buildInformation(context)),
              const SizedBox(width: 8),
              _buildMemberCount(context),
              if (onTap != null) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.chevron_right_rounded,
                  color: theme.colorScheme.primary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: _iconContainerSize,
      height: _iconContainerSize,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.groups_rounded,
        color: theme.colorScheme.primary,
        size: 28,
      ),
    );
  }

  Widget _buildInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_strings.coachActiveMembers, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          _strings.coachActiveMembersDescription,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildMemberCount(BuildContext context) {
    final theme = Theme.of(context);

    final animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(
        begin: animationsDisabled ? memberCount.toDouble() : 0,
        end: memberCount.toDouble(),
      ),
      duration: animationsDisabled
          ? Duration.zero
          : AppAnimationDuration.progress,
      curve: AppAnimationCurve.entrance,
      builder: (context, value, child) {
        return Text(
          value.round().toString(),
          style: theme.textTheme.headlineSmall?.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.bold,
          ),
        );
      },
    );
  }
}
