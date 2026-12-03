import 'package:flutter/material.dart';
import 'package:gymtactx/features/auth/login_page.dart';
import 'package:gymtactx/features/explore/explore_page.dart';
import 'package:gymtactx/features/main/main_page.dart';
import 'package:gymtactx/features/profile/profile_page.dart';
import 'package:gymtactx/features/splash/splash_page.dart';

import 'features/workout/workout_page.dart';
import 'product/language/app_strings.dart';
import 'product/theme/theme_controller.dart';
import 'product/theme/theme_scope.dart';
import 'features/statistics/statistics_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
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
        builder: (context, child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: _strings.appName,
            theme: _themeController.themeData,
            home: const SplashPage(nextPage: LoginPage()),
          );
        },
      ),
    );
  }
}
