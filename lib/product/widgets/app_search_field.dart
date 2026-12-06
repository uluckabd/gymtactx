import 'package:flutter/material.dart';

import '../animation/app_animation_duration.dart';
import '../animation/scale_tap_animation.dart';

class AppSearchField extends StatelessWidget {
  const AppSearchField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.onChanged,
    required this.onSubmitted,
    required this.onClear,
    this.animateClear = true,
    this.showClear,
  });

  final TextEditingController controller;
  final String hintText;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;
  final VoidCallback onClear;
  final bool animateClear;
  final bool? showClear;

  @override
  Widget build(BuildContext context) {
    final visible = showClear;
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: visible == null
            ? ValueListenableBuilder<TextEditingValue>(
                valueListenable: controller,
                builder: (context, value, child) =>
                    _buildClear(context, value.text.isNotEmpty),
              )
            : _buildClear(context, visible),
      ),
    );
  }

  Widget _buildClear(BuildContext context, bool visible) {
    final child = visible
        ? ScaleTapAnimation(
            key: animateClear ? const ValueKey('clear_search') : null,
            pressedScale: 0.90,
            child: IconButton(
              onPressed: onClear,
              icon: const Icon(Icons.close_rounded),
            ),
          )
        : SizedBox.shrink(
            key: animateClear ? const ValueKey('empty_search') : null,
          );

    if (!animateClear) return child;
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.fast,
      child: child,
    );
  }
}
