import 'package:flutter/material.dart';

import '../../../product/theme/app_card_decoration.dart';

class ExploreResultTile extends StatelessWidget {
  const ExploreResultTile({super.key, required this.onTap, required this.child});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const radius = 14.0;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: AppCardDecoration.outlined(
            Theme.of(context).colorScheme,
            radius: radius,
          ),
          child: child,
        ),
      ),
    );
  }
}
