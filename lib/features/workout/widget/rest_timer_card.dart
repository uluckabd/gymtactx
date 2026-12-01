import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../controller/workout_controller.dart';

class RestTimerCard extends StatelessWidget {
  const RestTimerCard({super.key, required this.controller});

  final WorkoutController controller;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, child) {
        if (!controller.isResting) {
          return const SizedBox.shrink();
        }

        return Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: _buildDecoration(context),
            child: Column(
              children: [
                _buildHeader(context),
                const SizedBox(height: 16),
                _buildActions(),
              ],
            ),
          ),
        );
      },
    );
  }

  BoxDecoration _buildDecoration(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      color: colorScheme.primary.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: colorScheme.primary.withValues(alpha: 0.65)),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(Icons.timer_outlined, color: theme.colorScheme.primary, size: 26),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            _strings.restTimer,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
        Text(
          _formattedRestTime,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        OutlinedButton(
          onPressed: () {
            controller.adjustRestTime(-15);
          },
          child: Text(_strings.reduceRestTime),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: () {
            controller.adjustRestTime(15);
          },
          child: Text(_strings.increaseRestTime),
        ),
        const Spacer(),
        ElevatedButton(
          onPressed: controller.skipRest,
          child: Text(_strings.skip),
        ),
      ],
    );
  }

  String get _formattedRestTime {
    final remaining = controller.remainingRestSeconds;

    final minutes = remaining ~/ 60;
    final seconds = remaining % 60;

    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
}
