import 'package:flutter/material.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/theme/app_semantic_colors.dart';
import 'package:gymtactx/product/widgets/app_status_summary.dart';

class ProgramRequestSummary extends StatelessWidget {
  const ProgramRequestSummary({
    super.key,
    required this.pendingCount,
    required this.inProgressCount,
    required this.completedCount,
  });

  final int pendingCount;
  final int inProgressCount;
  final int completedCount;

  static const _strings = AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppStatusSummary(
      items: [
        AppStatusSummaryItem(
          title: _strings.programRequestPending,
          count: pendingCount,
          color: theme.colorScheme.primary,
        ),
        AppStatusSummaryItem(
          title: _strings.programRequestInProgress,
          count: inProgressCount,
          color: theme.warningColor,
        ),
        AppStatusSummaryItem(
          title: _strings.programRequestCompleted,
          count: completedCount,
          color: theme.successColor,
        ),
      ],
    );
  }
}
