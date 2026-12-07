import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/dashboard/widget/coach_priority_card.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class CoachPrioritySection extends StatelessWidget {
  const CoachPrioritySection({
    super.key,
    required this.pendingRequestCount,
    required this.faultyMachineCount,
    this.onProgramRequestsTap,
    this.onFaultyMachinesTap,
  });

  final int pendingRequestCount;
  final int faultyMachineCount;

  final VoidCallback? onProgramRequestsTap;
  final VoidCallback? onFaultyMachinesTap;

  static const _strings = AppStrings();
  static const double _spacing = 12;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_strings.coachPriorityActions, style: theme.textTheme.titleLarge),
        const SizedBox(height: _spacing),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: CoachPriorityCard(
                  title: _strings.coachProgramRequests,
                  count: pendingRequestCount,
                  description: pendingRequestCount > 0
                      ? _strings.coachRequestsPending
                      : _strings.coachNoPendingRequests,
                  icon: Icons.assignment_outlined,
                  onTap: onProgramRequestsTap,
                ),
              ),
              const SizedBox(width: _spacing),
              Expanded(
                child: CoachPriorityCard(
                  title: _strings.coachFaultyMachines,
                  count: faultyMachineCount,
                  description: faultyMachineCount > 0
                      ? _strings.coachMachinesPending
                      : _strings.coachNoFaultyMachines,
                  icon: Icons.build_outlined,
                  isCritical: true,
                  onTap: onFaultyMachinesTap,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
