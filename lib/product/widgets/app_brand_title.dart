import 'package:flutter/material.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class AppBrandTitle extends StatelessWidget {
  const AppBrandTitle({super.key, this.subtitle});

  final String? subtitle;

  static const _strings = AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: _strings.brandName,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
            children: [
              TextSpan(
                text: _strings.brandAccent,
                style: TextStyle(color: theme.colorScheme.primary),
              ),
            ],
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 4,
            ),
          ),
        ],
      ],
    );
  }
}
