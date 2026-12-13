import 'package:flutter/widgets.dart';

class DemoModeScope extends InheritedWidget {
  const DemoModeScope({super.key, required this.enabled, required super.child});

  static const configured = bool.fromEnvironment('GYMTACTX_DEMO_MODE');

  final bool enabled;

  static bool enabledOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<DemoModeScope>()?.enabled ??
      configured;

  @override
  bool updateShouldNotify(DemoModeScope oldWidget) =>
      enabled != oldWidget.enabled;
}
