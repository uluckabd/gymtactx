import 'package:flutter/material.dart';

class AppStepIndicator extends StatelessWidget {
  const AppStepIndicator({
    super.key,
    required this.steps,
    required this.currentStep,
  });

  final List<String> steps;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int index = 0; index < steps.length; index++) ...[
          Expanded(child: _buildStep(context, index)),

          if (index < steps.length - 1)
            Padding(
              padding: const EdgeInsets.only(top: 17),
              child: Container(
                width: 20,
                height: 2,
                color: index < currentStep
                    ? theme.colorScheme.primary
                    : theme.colorScheme.outlineVariant,
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildStep(BuildContext context, int index) {
    final theme = Theme.of(context);

    final isCompleted = index < currentStep;
    final isSelected = index == currentStep;
    final isActive = isCompleted || isSelected;

    return Column(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.surface,
            border: Border.all(
              color: isActive
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
            ),
          ),
          alignment: Alignment.center,
          child: isCompleted
              ? Icon(Icons.check, size: 20, color: theme.colorScheme.onPrimary)
              : Text(
                  '${index + 1}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: isActive
                        ? theme.colorScheme.onPrimary
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
        ),

        const SizedBox(height: 8),

        Text(
          steps[index],
          textAlign: TextAlign.center,
          style: theme.textTheme.labelSmall?.copyWith(
            color: isActive
                ? theme.colorScheme.primary
                : theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
