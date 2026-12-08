import 'package:flutter/material.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/widgets/app_status_summary.dart';

class MemberSummary extends StatelessWidget {
  const MemberSummary({
    super.key,
    required this.totalCount,
    required this.activeCount,
    required this.expiringSoonCount,
    required this.expiredCount,
    this.action,
  });

  static const _strings = AppStrings();

  final int totalCount;
  final int activeCount;
  final int expiringSoonCount;
  final int expiredCount;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppStatusSummary(
      action: action,
      items: [
        AppStatusSummaryItem(
          title: _strings.memberTotal,
          count: totalCount,
          color: theme.colorScheme.onSurface,
        ),
        AppStatusSummaryItem(
          title: _strings.memberActive,
          count: activeCount,
          color: theme.colorScheme.primary,
        ),
        AppStatusSummaryItem(
          title: _strings.memberExpiringSoon,
          count: expiringSoonCount,
          color: theme.colorScheme.tertiary,
        ),
        AppStatusSummaryItem(
          title: _strings.memberExpired,
          count: expiredCount,
          color: theme.colorScheme.error,
        ),
      ],
    );
  }
}
