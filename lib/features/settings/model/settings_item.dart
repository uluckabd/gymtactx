import 'package:flutter/material.dart';

class SettingsItem {
  const SettingsItem({
    required this.title,
    required this.icon,
    required this.onTap,
    this.description,
    this.value,
    this.isDestructive = false,
  });

  final String title;
  final IconData icon;
  final VoidCallback onTap;

  final String? description;
  final String? value;

  final bool isDestructive;
}
