import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:gymtactx/features/main/view/main_page.dart';
import 'package:gymtactx/main.dart';
import 'package:gymtactx/product/preferences/theme_preferences.dart';
import 'package:gymtactx/product/theme/app_theme.dart';
import 'package:gymtactx/product/theme/app_theme_type.dart';
import 'package:gymtactx/product/theme/theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('unknown, missing and mistyped values fall back to Neon Lime', () async {
    for (final value in [null, 'unknown-theme', 24]) {
      SharedPreferences.setMockInitialValues({
        if (value != null) ThemePreferences.key: value,
      });
      final preferences = ThemePreferences(
        await SharedPreferences.getInstance(),
      );
      expect(preferences.read(), AppThemeType.neonLime);
    }
  });

  test('writes are ordered even when an earlier theme write is slow', () async {
    final first = Completer<void>();
    final writes = <AppThemeType>[];
    final controller = ThemeController(
      persist: (value) async {
        writes.add(value);
        if (writes.length == 1) await first.future;
      },
    );
    addTearDown(controller.dispose);
    final earlier = controller.changeTheme(AppThemeType.electricBlue);
    final latest = controller.changeTheme(AppThemeType.carbonWhite);
    await Future<void>.delayed(Duration.zero);
    expect(controller.currentTheme, AppThemeType.carbonWhite);
    expect(writes, [AppThemeType.electricBlue]);
    first.complete();
    await Future.wait([earlier, latest]);
    expect(writes, [AppThemeType.electricBlue, AppThemeType.carbonWhite]);
  });

  test('last theme survives logout and a new preference reader', () async {
    SharedPreferences.setMockInitialValues({});
    final platform = await SharedPreferences.getInstance();
    final preferences = ThemePreferences(platform);
    final controller = ThemeController(persist: preferences.write);
    final session = AppSession();
    addTearDown(controller.dispose);
    addTearDown(session.dispose);
    controller.changeTheme(AppThemeType.electricBlue);
    await controller.changeTheme(AppThemeType.cyberPurple);
    session.end();
    expect(platform.getString(ThemePreferences.key), 'cyber-purple');
    expect(
      ThemePreferences(await SharedPreferences.getInstance()).read(),
      AppThemeType.cyberPurple,
    );
    expect(platform.getKeys(), {ThemePreferences.key});
  });

  testWidgets('restored theme is present on the first app frame', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      ThemePreferences.key: 'carbon-white',
    });
    final platform = await SharedPreferences.getInstance();
    final preferences = ThemePreferences(platform);
    await tester.pumpWidget(
      GymtactXApp(
        demoMode: false,
        initialTheme: preferences.read(),
        themePreferences: preferences,
      ),
    );
    final context = tester.element(find.byType(MainPage));
    expect(
      Theme.of(context).colorScheme,
      AppTheme.getTheme(AppThemeType.carbonWhite).colorScheme,
    );
  });
}
