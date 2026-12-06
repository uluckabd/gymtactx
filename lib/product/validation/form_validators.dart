import 'package:flutter/widgets.dart';

final _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

String? validateRequired(String? value, String message) =>
    (value ?? '').trim().isEmpty ? message : null;

String? validateEmail(
  String? value, {
  required String requiredMessage,
  required String invalidMessage,
}) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return requiredMessage;
  return _emailPattern.hasMatch(email) ? null : invalidMessage;
}

AutovalidateMode validateAfterSubmit(bool submitted) =>
    submitted ? AutovalidateMode.onUserInteraction : AutovalidateMode.disabled;
