import 'package:gymtactx/features/auth/session/app_session.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';
import '../controller/explore_favorites_controller.dart';

class ExploreFavoriteButton extends StatefulWidget {
  const ExploreFavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onTap,
  });

  final bool Function() isFavorite;
  final VoidCallback onTap;

  @override
  State<ExploreFavoriteButton> createState() => _ExploreFavoriteButtonState();
}

class _ExploreFavoriteButtonState extends State<ExploreFavoriteButton> {
  final AppStrings _strings = const AppStrings();

  final ExploreFavoritesController _controller =
      AppSession.shared.favorites;

  late bool _isSaved;

  @override
  void initState() {
    super.initState();

    _isSaved = widget.isFavorite();
    _controller.addListener(_handleFavoriteChanged);
  }

  @override
  void didUpdateWidget(covariant ExploreFavoriteButton oldWidget) {
    super.didUpdateWidget(oldWidget);

    _isSaved = widget.isFavorite();
  }

  void _handleFavoriteChanged() {
    if (!mounted) return;

    final bool isSaved = widget.isFavorite();

    if (_isSaved == isSaved) return;

    setState(() {
      _isSaved = isSaved;
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTapAnimation(
      pressedScale: 0.85,
      child: IconButton(
        onPressed: _handleTap,
        tooltip: _isSaved
            ? _strings.removeFromFavorites
            : _strings.addToFavorites,
        icon: _buildAnimatedIcon(context, _isSaved),
      ),
    );
  }

  static Widget _buildFavoriteTransition(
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

  Widget _buildAnimatedIcon(BuildContext context, bool isSaved) {
    final theme = Theme.of(context);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return AnimatedSwitcher(
      duration: areAnimationsDisabled
          ? Duration.zero
          : AppAnimationDuration.normal,
      switchInCurve: AppAnimationCurve.entrance,
      switchOutCurve: AppAnimationCurve.exit,
      transitionBuilder: _buildFavoriteTransition,
      child: TweenAnimationBuilder<double>(
        key: ValueKey(isSaved),
        tween: Tween<double>(
          begin: isSaved && !areAnimationsDisabled ? 0.80 : 1.0,
          end: 1.0,
        ),
        duration: areAnimationsDisabled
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
    final bool wasSaved = widget.isFavorite();

    widget.onTap();

    final bool isSaved = widget.isFavorite();

    if (wasSaved == isSaved) return;

    if (isSaved) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_handleFavoriteChanged);
    super.dispose();
  }
}
