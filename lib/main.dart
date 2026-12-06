import 'package:flutter/material.dart';
import 'package:gymtactx/features/main/view/main_page.dart';
import 'product/animation/app_animation_curve.dart';
import 'product/animation/app_animation_duration.dart';
import 'product/language/app_strings.dart';
import 'product/theme/theme_controller.dart';
import 'product/theme/theme_scope.dart';

void main() {
  runApp(const GymtactXApp());
}

class GymtactXApp extends StatefulWidget {
  const GymtactXApp({super.key});

  @override
  State<GymtactXApp> createState() => _GymtactXAppState();
}

class _GymtactXAppState extends State<GymtactXApp> {
  final _strings = const AppStrings();

  final ThemeController _themeController = ThemeController();

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeScope(
      controller: _themeController,
      child: ListenableBuilder(
        listenable: _themeController,
        child: const MainPage(),
        builder: (context, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: _strings.appName,
            theme: _themeController.themeData,
            themeAnimationDuration:
                MediaQuery.maybeOf(context)?.disableAnimations == true
                ? Duration.zero
                : AppAnimationDuration.theme,
            themeAnimationCurve: AppAnimationCurve.smooth,
            home: child,
          );
        },
      ),
    );
  }
}
