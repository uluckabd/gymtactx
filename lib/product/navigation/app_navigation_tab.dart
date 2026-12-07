import 'package:flutter/material.dart';

abstract interface class AppNavigationTab {
  String get title;

  IconData get icon;

  IconData get selectedIcon;
}
