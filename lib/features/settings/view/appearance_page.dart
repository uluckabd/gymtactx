import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../../../product/theme/app_theme.dart';
import '../../../product/theme/app_theme_palette.dart';
import '../../../product/theme/app_theme_type.dart';
import '../../../product/theme/theme_scope.dart';

class AppearancePage extends StatelessWidget {
  const AppearancePage({super.key});

  final _strings = const AppStrings();

  final double _padding = 16;
  final double _spacing = 16;

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildBody(context));
  }

  AppBar _buildAppBar() {
    return AppBar(title: Text(_strings.appearance));
  }

  Widget _buildBody(BuildContext context) {
    final controller = ThemeScope.of(context);

    return SafeArea(
      child: ListView.builder(
        padding: EdgeInsets.all(_padding),
        itemCount: AppThemeType.values.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: EdgeInsets.only(bottom: _spacing),
              child: FadeSlideAnimation(child: _buildHeader(context)),
            );
          }

          final type = AppThemeType.values[index - 1];

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: FadeSlideAnimation(
              key: ValueKey(type),
              delay: AppAnimationDuration.staggerInterval * index,
              child: ScaleTapAnimation(
                pressedScale: 0.97,
                child: _ThemeOptionCard(
                  title: _getThemeName(type),
                  palette: AppTheme.getPalette(type),
                  isSelected: controller.currentTheme == type,
                  onTap: () {
                    if (controller.currentTheme == type) return;

                    controller.changeTheme(type);
                  },
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final currentTheme = ThemeScope.of(context).currentTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_strings.selectTheme, style: theme.textTheme.titleLarge),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.normal,
          switchInCurve: AppAnimationCurve.entrance,
          switchOutCurve: AppAnimationCurve.exit,
          layoutBuilder: (currentChild, previousChildren) {
            return Stack(
              alignment: Alignment.centerLeft,
              children: [
                ...previousChildren,
                if (currentChild != null) currentChild,
              ],
            );
          },
          child: Text(
            _strings.activeThemeLabel(_getThemeName(currentTheme)),
            key: ValueKey(currentTheme),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  String _getThemeName(AppThemeType type) {
    switch (type) {
      case AppThemeType.neonLime:
        return _strings.neonLime;

      case AppThemeType.electricBlue:
        return _strings.electricBlue;

      case AppThemeType.cyberPurple:
        return _strings.cyberPurple;

      case AppThemeType.carbonWhite:
        return _strings.carbonWhite;
    }
  }
}

class _ThemeOptionCard extends StatelessWidget {
  const _ThemeOptionCard({
    required this.title,
    required this.palette,
    required this.isSelected,
    required this.onTap,
  });

  final String title;
  final AppThemePalette palette;
  final bool isSelected;
  final VoidCallback onTap;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.theme,
      curve: AppAnimationCurve.smooth,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? colorScheme.primary : colorScheme.outline,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _buildHeader(context),
                const SizedBox(height: 12),
                _buildPreview(),
                const SizedBox(height: 12),
                _buildColorPalette(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: palette.primary,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            palette.isDark
                ? Icons.dark_mode_outlined
                : Icons.light_mode_outlined,
            color: palette.onPrimary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                palette.isDark ? _strings.darkTheme : _strings.lightTheme,
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
        _buildSelectionIndicator(context),
      ],
    );
  }

  Widget _buildPreview() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        children: [
          _buildPreviewHeader(),
          const SizedBox(height: 10),
          _buildPreviewContent(),
        ],
      ),
    );
  }

  Widget _buildPreviewHeader() {
    return Row(
      children: [
        Icon(Icons.bolt, size: 20, color: palette.primary),
        const SizedBox(width: 4),
        Text(
          _strings.appName,
          style: TextStyle(
            color: palette.primaryText,
            fontSize: 13,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        Icon(Icons.settings_outlined, color: palette.primary, size: 18),
      ],
    );
  }

  Widget _buildPreviewContent() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _strings.workout,
            style: TextStyle(
              color: palette.primaryText,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          _buildAnimatedPreviewProgress(),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: palette.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _strings.startWorkout,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.onPrimary,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColorPalette() {
    final colors = [
      palette.background,
      palette.surface,
      palette.primary,
      palette.secondary,
      palette.primaryText,
    ];

    return Row(
      children: List.generate(colors.length, (index) {
        return Expanded(
          child: Container(
            height: 16,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: colors[index],
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: palette.border),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSelectionIndicator(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return AnimatedSwitcher(
      duration: areAnimationsDisabled
          ? Duration.zero
          : AppAnimationDuration.normal,
      transitionBuilder: _buildSelectionTransition,
      child: Icon(
        isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
        key: ValueKey(isSelected),
        color: isSelected ? colorScheme.primary : colorScheme.outline,
      ),
    );
  }

  static Widget _buildSelectionTransition(
    Widget child,
    Animation<double> animation,
  ) {
    return FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.65, end: 1.0).animate(animation),
        child: child,
      ),
    );
  }

  Widget _buildAnimatedPreviewProgress() {
    return Builder(
      builder: (context) {
        final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(
          context,
        );

        return TweenAnimationBuilder<double>(
          tween: Tween<double>(
            begin: areAnimationsDisabled ? 0.65 : 0.0,
            end: 0.65,
          ),
          duration: areAnimationsDisabled
              ? Duration.zero
              : AppAnimationDuration.progress,
          curve: AppAnimationCurve.entrance,
          builder: (context, value, child) {
            return ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: value,
                minHeight: 5,
                color: palette.primary,
                backgroundColor: palette.border,
              ),
            );
          },
        );
      },
    );
  }
}
