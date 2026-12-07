import 'package:flutter/material.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/widgets/app_status_summary.dart';

class GymInventorySummary extends StatelessWidget {
  const GymInventorySummary({
    super.key,
    required this.activeCount,
    required this.faultyCount,
    required this.maintenanceCount,
  });

  static const _strings = AppStrings();

  final int activeCount;
  final int faultyCount;
  final int maintenanceCount;

  int get _totalCount => activeCount + faultyCount + maintenanceCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppStatusSummary(
      items: [
        AppStatusSummaryItem(
          title: _strings.gymMachineTotal,
          count: _totalCount,
          color: theme.colorScheme.onSurface,
        ),
        AppStatusSummaryItem(
          title: _strings.gymMachineActive,
          count: activeCount,
          color: theme.colorScheme.primary,
        ),
        AppStatusSummaryItem(
          title: _strings.gymMachineFaulty,
          count: faultyCount,
          color: theme.colorScheme.error,
        ),
        AppStatusSummaryItem(
          title: _strings.gymMachineMaintenance,
          count: maintenanceCount,
          color: theme.colorScheme.tertiary,
        ),
      ],
    );
  }
}
