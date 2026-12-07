import 'package:flutter/material.dart';

class CoachPriorityCard extends StatelessWidget {
  const CoachPriorityCard({
    super.key,
    required this.title,
    required this.count,
    required this.description,
    required this.icon,
    this.isCritical = false,
    this.onTap,
  });

  final String title;
  final int count;
  final String description;
  final IconData icon;
  final bool isCritical;
  final VoidCallback? onTap;

  static const double _padding = 14;
  static const double _radius = 16;
  static const double _iconSize = 26;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final hasCriticalIssue = isCritical && count > 0;

    final color = hasCriticalIssue ? colorScheme.error : colorScheme.primary;

    return Card(
      margin: EdgeInsets.zero,
      color: hasCriticalIssue
          ? Color.alphaBlend(color.withValues(alpha: 0.06), colorScheme.surface)
          : colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: BorderSide(color: hasCriticalIssue ? color : colorScheme.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildIcons(color),

              const SizedBox(height: 12),

              Text(
                count.toString(),
                style: theme.textTheme.headlineMedium?.copyWith(color: color),
              ),

              const SizedBox(height: 4),

              Text(title, style: theme.textTheme.titleMedium),

              const SizedBox(height: 4),

              Text(description, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcons(Color color) {
    return Row(
      children: [
        Icon(icon, color: color, size: _iconSize),
        const Spacer(),
        if (onTap != null)
          Icon(Icons.arrow_outward_rounded, color: color, size: 18),
      ],
    );
  }
}
