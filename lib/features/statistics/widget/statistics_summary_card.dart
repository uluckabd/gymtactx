import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/app_animation_curve.dart';

class StatisticsSummaryCard extends StatelessWidget {
  const StatisticsSummaryCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.numericValue,
    this.valueFormatter,
  });

  final IconData icon;
  final String title;
  final String value;

  final num? numericValue;
  final String Function(double)? valueFormatter;

  final double _padding = 14;
  final double _radius = 16;
  final double _iconSize = 36;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(_padding),
      decoration: _buildDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildIcon(context),
          const Spacer(),
          _buildValue(context),
          const SizedBox(height: 6),
          _buildTitle(context),
        ],
      ),
    );
  }

  BoxDecoration _buildDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(_radius),
      border: Border.all(color: colorScheme.outline),
    );
  }

  Widget _buildIcon(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: _iconSize,
      height: _iconSize,
      decoration: BoxDecoration(
        color: colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 22, color: colorScheme.primary),
    );
  }

  Widget _buildValue(BuildContext context) {
    final num? number = numericValue;
    final formatter = valueFormatter;

    if (number == null || formatter == null) {
      return _buildValueText(context, value);
    }

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    if (areAnimationsDisabled) {
      return _buildValueText(context, formatter(number.toDouble()));
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: number.toDouble()),
      duration: AppAnimationDuration.progress,
      curve: AppAnimationCurve.entrance,
      builder: (context, animatedValue, child) {
        return _buildValueText(context, formatter(animatedValue));
      },
    );
  }

  Widget _buildValueText(BuildContext context, String text) {
    final theme = Theme.of(context);

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: theme.textTheme.headlineSmall?.copyWith(
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.bodySmall,
    );
  }
}
