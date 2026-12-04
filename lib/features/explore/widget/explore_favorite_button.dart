import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';
import '../controller/explore_favorites_controller.dart';

class ExploreFavoriteButton extends StatelessWidget {
  const ExploreFavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onTap,
  });

  final bool Function() isFavorite;
  final VoidCallback onTap;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ExploreFavoritesController.instance,
      builder: (context, child) {
        final bool isSaved = isFavorite();

        return ScaleTapAnimation(
          pressedScale: 0.85,
          child: IconButton(
            onPressed: _handleTap,
            tooltip: isSaved
                ? _strings.removeFromFavorites
                : _strings.addToFavorites,
            icon: _buildAnimatedIcon(context, isSaved),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedIcon(BuildContext context, bool isSaved) {
    final theme = Theme.of(context);

    final bool animationsDisabled = MediaQuery.disableAnimationsOf(context);

    return AnimatedSwitcher(
      duration: animationsDisabled
          ? Duration.zero
          : AppAnimationDuration.normal,
      switchInCurve: AppAnimationCurve.entrance,
      switchOutCurve: AppAnimationCurve.exit,
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.65, end: 1.0).animate(animation),
            child: child,
          ),
        );
      },
      child: TweenAnimationBuilder<double>(
        key: ValueKey(isSaved),
        tween: Tween<double>(
          begin: isSaved && !animationsDisabled ? 0.80 : 1.0,
          end: 1.0,
        ),
        duration: animationsDisabled
            ? Duration.zero
            : AppAnimationDuration.slow,
        curve: AppAnimationCurve.softBounce,
        builder: (context, scale, child) {
          return Transform.scale(scale: scale, child: child);
        },
        child: Icon(
          isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  void _handleTap() {
    final bool wasSaved = isFavorite();

    onTap();

    if (wasSaved != isFavorite()) {
      if (isFavorite()) {
        HapticFeedback.lightImpact();
      } else {
        HapticFeedback.selectionClick();
      }
    }
  }
}
