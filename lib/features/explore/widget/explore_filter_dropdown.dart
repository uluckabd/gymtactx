import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';

class ExploreFilterDropdown<T extends Enum> extends StatelessWidget {
  const ExploreFilterDropdown({
    super.key,
    required this.label,
    required this.allLabel,
    required this.value,
    required this.values,
    required this.titleBuilder,
    required this.onChanged,
    this.horizontalPadding = 12,
    this.icon = const Icon(Icons.keyboard_arrow_down_rounded),
  });

  final double horizontalPadding;
  final Widget? icon;
  final String label;
  final String allLabel;

  final T? value;
  final List<T> values;

  final String Function(T) titleBuilder;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.normal,
          curve: AppAnimationCurve.smooth,
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: value == null
                  ? theme.colorScheme.outline
                  : theme.colorScheme.primary,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value?.index ?? -1,
              isExpanded: true,
              dropdownColor: theme.colorScheme.surface,
              icon: icon,
              items: [
                DropdownMenuItem<int>(value: -1, child: Text(allLabel)),
                ...values.map(
                  (item) => DropdownMenuItem<int>(
                    value: item.index,
                    child: Text(
                      titleBuilder(item),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: (index) {
                if (index == null) return;

                if (index == -1) {
                  onChanged(null);
                  return;
                }

                onChanged(values.firstWhere((item) => item.index == index));
              },
            ),
          ),
        ),
      ],
    );
  }
}
