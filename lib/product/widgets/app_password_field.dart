import 'package:flutter/material.dart';

class AppPasswordField extends StatefulWidget {
  const AppPasswordField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.focusNode,
    this.validator,
    this.onSubmitted,
    this.autofillHints,
    this.textInputAction = TextInputAction.done,
  });

  final TextEditingController controller;
  final FocusNode? focusNode;
  final String hintText;
  final IconData prefixIcon;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final TextInputAction textInputAction;

  @override
  State<AppPasswordField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends State<AppPasswordField> {
  bool _isPasswordHidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      autocorrect: false,
      enableSuggestions: false,
      controller: widget.controller,
      focusNode: widget.focusNode,
      obscureText: _isPasswordHidden,
      validator: widget.validator,
      onFieldSubmitted: widget.onSubmitted,
      autofillHints: widget.autofillHints,
      textInputAction: widget.textInputAction,
      decoration: _buildDecoration(),
    );
  }

  InputDecoration _buildDecoration() {
    return InputDecoration(
      hintText: widget.hintText,
      prefixIcon: Icon(widget.prefixIcon),
      suffixIcon: _buildVisibilityButton(),
    );
  }

  Widget _buildVisibilityButton() {
    return IconButton(
      onPressed: _togglePasswordVisibility,
      icon: Icon(_visibilityIcon),
    );
  }

  IconData get _visibilityIcon {
    if (_isPasswordHidden) {
      return Icons.visibility_off_outlined;
    } else {
      return Icons.visibility_outlined;
    }
  }

  void _togglePasswordVisibility() {
    setState(() {
      _isPasswordHidden = !_isPasswordHidden;
    });
  }
}
