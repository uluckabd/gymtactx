import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';

class AppStatusSummaryItem {
  const AppStatusSummaryItem({
    required this.title,
    required this.count,
    required this.color,
  });

  final String title;
  final int count;
  final Color color;
}

class AppStatusSummary extends StatelessWidget {
  const AppStatusSummary({super.key, required this.items, this.action});

  final List<AppStatusSummaryItem> items;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: items.map((item) {
                return Expanded(child: _StatusSummaryItem(data: item));
              }).toList(),
            ),

            if (action != null) ...[
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 12),
              SizedBox(width: double.infinity, child: action!),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusSummaryItem extends StatelessWidget {
  const _StatusSummaryItem({required this.data});

  final AppStatusSummaryItem data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: animationsDisabled ? data.count.toDouble() : 0,
            end: data.count.toDouble(),
          ),
          duration: animationsDisabled
              ? Duration.zero
              : AppAnimationDuration.progress,
          curve: AppAnimationCurve.entrance,
          builder: (context, value, child) {
            return Text(
              value.round().toString(),
              style: theme.textTheme.headlineMedium?.copyWith(
                color: data.color,
              ),
            );
          },
        ),
        const SizedBox(height: 6),
        Text(
          data.title,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }
}
