import 'package:flutter/material.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/widgets/app_brand_title.dart';

class CoachDashboardHeader extends StatelessWidget
    implements PreferredSizeWidget {
  const CoachDashboardHeader({super.key, this.notificationWidget});

  final Widget? notificationWidget;

  static const _strings = AppStrings();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: const Icon(Icons.bolt_rounded, size: 30),
      title: AppBrandTitle(subtitle: _strings.coachBrandLabel),
      actions: [
        if (notificationWidget != null) notificationWidget!,
        const SizedBox(width: 6),
      ],
    );
  }
}
