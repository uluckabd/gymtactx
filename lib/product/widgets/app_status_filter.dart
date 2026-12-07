import 'package:flutter/material.dart';

class AppStatusFilter<T extends Object> extends StatelessWidget {
  const AppStatusFilter({
    super.key,
    required this.segments,
    required this.selectedValue,
    required this.onChanged,
  });

  final List<ButtonSegment<T>> segments;
  final T selectedValue;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SizedBox(
      width: double.infinity,
      child: SegmentedButton<T>(
        showSelectedIcon: false,
        segments: segments,
        selected: {selectedValue},
        onSelectionChanged: (selection) {
          if (selection.isEmpty) return;

          onChanged(selection.first);
        },
        style: ButtonStyle(
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 4, vertical: 12),
          ),
          backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            return states.contains(WidgetState.selected)
                ? colors.primary
                : colors.surface;
          }),
          foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            return states.contains(WidgetState.selected)
                ? colors.onPrimary
                : colors.onSurfaceVariant;
          }),
          side: WidgetStatePropertyAll(BorderSide(color: colors.outline)),
          textStyle: WidgetStatePropertyAll(theme.textTheme.labelMedium),
        ),
      ),
    );
  }
}
