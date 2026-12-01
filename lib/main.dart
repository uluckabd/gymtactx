import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gymtactx/features/achievements/achievements_page.dart';
import 'package:gymtactx/features/calendar/calendar_page.dart';
import 'package:gymtactx/features/gym/my_gym_page.dart';
import 'package:gymtactx/features/profile/profile_page.dart';
import 'package:gymtactx/features/program/program_page.dart';
import 'package:gymtactx/features/workout/workout_page.dart';
import 'features/auth/reset_password_page.dart';
import 'features/progress/progress_page.dart';
import 'features/auth/login_page.dart';
import 'product/constants/app_colors.dart';
import 'product/language/app_strings.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  final _colors = const AppColors();
  final _strings = const AppStrings();

  final double _inputRadius = 12;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: _strings.appName,
      theme: _buildTheme(),
      home: const WorkoutPage(),
    );
  }

  ThemeData _buildTheme() {
    return ThemeData.dark().copyWith(
      scaffoldBackgroundColor: _colors.backgroundBlack,

      colorScheme: ColorScheme.dark(
        primary: _colors.neonGreen,
        onPrimary: _colors.backgroundBlack,
        surface: _colors.backgroundBlack,
        onSurface: _colors.primaryText,
      ),

      appBarTheme: AppBarTheme(
        foregroundColor: _colors.neonGreen,
        backgroundColor: _colors.backgroundBlack,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        elevation: 0,
        centerTitle: true,
      ),

      textTheme: ThemeData.dark().textTheme.copyWith(
        headlineLarge: TextStyle(
          color: _colors.neonGreen,
          fontWeight: FontWeight.bold,
        ),
        bodyMedium: TextStyle(color: _colors.secondaryText),
        headlineSmall: TextStyle(
          color: _colors.neonGreen,
          fontWeight: FontWeight.bold,
        ),
      ),

      inputDecorationTheme: InputDecorationTheme(
        border: _buildInputBorder(_colors.inputBorder),
        enabledBorder: _buildInputBorder(_colors.inputBorder),
        focusedBorder: _buildInputBorder(_colors.neonGreen),
        errorBorder: _buildInputBorder(_colors.errorRed),
        focusedErrorBorder: _buildInputBorder(_colors.neonGreen),
        prefixIconColor: _colors.secondaryText,
        suffixIconColor: _colors.secondaryText,

        hintStyle: TextStyle(color: _colors.secondaryText),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
            if (states.contains(WidgetState.disabled)) {
              return _colors.disabledButton;
            } else {
              return _colors.neonGreen;
            }
          }),
          foregroundColor: WidgetStatePropertyAll(_colors.backgroundBlack),
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: _colors.neonGreen),
      ),
    );
  }

  OutlineInputBorder _buildInputBorder(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(_inputRadius),
      borderSide: BorderSide(color: color),
    );
  }
}
