import 'package:flutter/material.dart';

class AppScrollableFilter<T extends Object> extends StatelessWidget {
  const AppScrollableFilter({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.labelBuilder,
    required this.onChanged,
  });

  final List<T> options;
  final T selectedValue;
  final String Function(T) labelBuilder;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final option in options)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(labelBuilder(option)),
                selected: selectedValue == option,
                showCheckmark: false,
                selectedColor: theme.colorScheme.primary,
                labelStyle: theme.textTheme.labelMedium?.copyWith(
                  color: selectedValue == option
                      ? theme.colorScheme.onPrimary
                      : theme.colorScheme.onSurface,
                ),
                onSelected: (selected) {
                  if (selected) {
                    onChanged(option);
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}
