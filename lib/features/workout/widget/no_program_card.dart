import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';

class NoProgramCard extends StatelessWidget {
  const NoProgramCard({super.key, required this.onFreeWorkoutPressed});

  final VoidCallback onFreeWorkoutPressed;

  final _strings = const AppStrings();

  final double _radius = 16;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: _buildDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildIcon(context),
          const SizedBox(height: 24),
          Text(
            _strings.noWorkoutProgram,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          Text(
            _strings.noWorkoutProgramDescription,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          Text(
            _strings.freeWorkoutDescription,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 24),
          _buildButton(),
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

  Widget _buildIcon(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return CircleAvatar(
      radius: 42,
      backgroundColor: colorScheme.primary.withValues(alpha: 0.10),
      child: Icon(
        Icons.assignment_outlined,
        size: 44,
        color: colorScheme.primary,
      ),
    );
  }

  Widget _buildButton() {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: onFreeWorkoutPressed,
        child: Text(_strings.createFreeWorkout),
      ),
    );
  }
}
