import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';

class RestDayCard extends StatelessWidget {
  const RestDayCard({
    super.key,
    required this.onFreeWorkoutPressed,
    this.nextWorkoutTitle,
    this.nextWorkoutDate,
  });

  final VoidCallback onFreeWorkoutPressed;

  final String? nextWorkoutTitle;
  final String? nextWorkoutDate;

  final _strings = const AppStrings();

  final double _radius = 16;
  final double _spacing = 20;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: _buildDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildInformation(context),
          if (nextWorkoutTitle != null) ...[
            SizedBox(height: _spacing),
            const Divider(),
            SizedBox(height: _spacing),
            _buildNextWorkout(context),
          ],
          SizedBox(height: _spacing),
          _buildFreeWorkoutButton(),
        ],
      ),
    );
  }

  BoxDecoration _buildDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      borderRadius: BorderRadius.circular(_radius),
      color: colorScheme.primary.withValues(alpha: 0.06),
      border: Border.all(color: colorScheme.primary.withValues(alpha: 0.25)),
    );
  }

  Widget _buildInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        CircleAvatar(
          radius: 42,
          backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.10),
          child: Icon(
            Icons.nightlight_round,
            size: 44,
            color: theme.colorScheme.primary,
          ),
        ),
        SizedBox(height: _spacing),
        Text(_strings.restDay, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text(
          _strings.restDayDescription,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        const SizedBox(height: 8),
        Text(
          _strings.restDayMotivation,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _buildNextWorkout(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(
          Icons.calendar_month_outlined,
          color: theme.colorScheme.primary,
          size: 28,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_strings.nextWorkout, style: theme.textTheme.titleSmall),
              const SizedBox(height: 6),
              Text(
                [
                  if (nextWorkoutDate != null) nextWorkoutDate!,
                  nextWorkoutTitle!,
                ].join(' · '),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFreeWorkoutButton() {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: onFreeWorkoutPressed,
        child: Text(_strings.freeWorkout),
      ),
    );
  }
}
