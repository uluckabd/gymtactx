import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/main/view/coach_main_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'features/auth/session/app_session.dart';
import 'features/auth/session/demo_mode_scope.dart';
import 'features/auth/data/demo_account.dart';
import 'features/auth/session/startup_policy.dart';
import 'features/auth/view/login_page.dart';
import 'package:gymtactx/features/main/view/main_page.dart';
import 'product/animation/app_animation_curve.dart';
import 'product/animation/app_animation_duration.dart';
import 'product/language/app_strings.dart';
import 'product/preferences/theme_preferences.dart';
import 'product/theme/app_theme_type.dart';
import 'product/theme/theme_controller.dart';
import 'product/theme/theme_scope.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ThemePreferences? preferences;
  var initialTheme = AppThemeType.neonLime;
  try {
    preferences = ThemePreferences(await SharedPreferences.getInstance());
    initialTheme = preferences.read();
  } catch (_) {
    debugPrint('Theme preference could not be loaded.');
  }
  runApp(
    GymtactXApp(
      initialTheme: initialTheme,
      themePreferences: preferences,
      coachPreview: const bool.fromEnvironment('GYMTACTX_COACH_PREVIEW'),
    ),
  );
}

class GymtactXApp extends StatefulWidget {
  const GymtactXApp({
    super.key,
    this.startup = const StartupPolicy.demo(),
    this.initialTheme = AppThemeType.neonLime,
    this.themePreferences,
    this.coachPreview = false,
    this.demoMode = DemoModeScope.configured,
  });

  final StartupPolicy startup;
  final AppThemeType initialTheme;
  final ThemePreferences? themePreferences;
  final bool coachPreview;
  final bool demoMode;

  @override
  State<GymtactXApp> createState() => _GymtactXAppState();
}

class _GymtactXAppState extends State<GymtactXApp> {
  final _strings = const AppStrings();

  late final Widget _startupPage;

  late final ThemeController _themeController = ThemeController(
    initialTheme: widget.initialTheme,
    persist: widget.themePreferences?.write,
  );

  @override
  void initState() {
    super.initState();
    if (!widget.demoMode && kDebugMode && widget.coachPreview) {
      AppSession.shared.startDemo(DemoAccount.coachUsername);
      _startupPage = CoachMainPage(
        gymId: AppSession.demoIdentity.gymId,
        coachId: DemoAccount.coachId,
      );
      return;
    }

    final session = AppSession.shared;
    switch (widget.startup.resolve(session, demoMode: widget.demoMode)) {
      case StartupDestination.coach:
        _startupPage = CoachMainPage(
          gymId: session.identity!.gymId,
          coachId: DemoAccount.coachId,
        );
      case StartupDestination.main:
        if (session.identity == null || session.demoRole == DemoAccountRole.coach) {
          session.start(AppSession.demoIdentity);
        }
        _startupPage = const MainPage();
      case StartupDestination.login:
        session.end();
        _startupPage = const LoginPage();
    }
  }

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
        child: _startupPage,
        builder: (context, child) {
          return MaterialApp(
            builder: (context, navigator) =>
                DemoModeScope(enabled: widget.demoMode, child: navigator!),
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
