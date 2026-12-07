import 'package:flutter/material.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/theme/app_semantic_colors.dart';
import 'package:gymtactx/product/widgets/app_status_summary.dart';

class MachineFaultSummary extends StatelessWidget {
  const MachineFaultSummary({
    super.key,
    required this.reportedCount,
    required this.maintenanceCount,
    required this.resolvedCount,
  });

  final int reportedCount;
  final int maintenanceCount;
  final int resolvedCount;

  static const _strings = AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppStatusSummary(
      items: [
        AppStatusSummaryItem(
          title: _strings.machineFaultReported,
          count: reportedCount,
          color: theme.colorScheme.error,
        ),
        AppStatusSummaryItem(
          title: _strings.machineFaultMaintenance,
          count: maintenanceCount,
          color: theme.warningColor,
        ),
        AppStatusSummaryItem(
          title: _strings.machineFaultResolved,
          count: resolvedCount,
          color: theme.successColor,
        ),
      ],
    );
  }
}
