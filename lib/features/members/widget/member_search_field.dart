import 'package:flutter/material.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class MemberSearchField extends StatelessWidget {
  const MemberSearchField({
    super.key,
    required this.controller,
    required this.onChanged,
  });

  static const _strings = AppStrings();

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        hintText: _strings.memberSearchHint,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _buildClearButton(),
      ),
    );
  }

  Widget _buildClearButton() {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, child) {
        if (value.text.isEmpty) {
          return const SizedBox.shrink();
        }

        return IconButton(
          onPressed: () {
            controller.clear();
            onChanged('');
          },
          icon: const Icon(Icons.close),
        );
      },
    );
  }
}
