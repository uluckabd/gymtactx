import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/app_page_transition.dart';
import '../../../product/language/app_strings.dart';
import '../widget/animated_splash_logo.dart';
import '../widget/splash_loading_indicator.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.nextPage});

  final Widget nextPage;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  final AppStrings _strings = const AppStrings();

  late final AnimationController _controller;

  late final Animation<double> _logoAnimation;
  late final Animation<double> _brandAnimation;
  late final Animation<double> _sloganAnimation;
  late final Animation<double> _loadingAnimation;
  late final Animation<Offset> _brandSlideAnimation;
  late final Animation<Offset> _sloganSlideAnimation;

  bool _hasStarted = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    _initializeAnimations();
  }

  // Animasyonların oluşturulması

  void _initializeAnimations() {
    _controller = AnimationController(
      vsync: this,
      duration: AppAnimationDuration.splash,
    );

    _logoAnimation = _createAnimation(
      begin: 0.0,
      end: 0.50,
      curve: AppAnimationCurve.smooth,
    );

    _brandAnimation = _createAnimation(
      begin: 0.20,
      end: 0.58,
      curve: AppAnimationCurve.entrance,
    );

    _sloganAnimation = _createAnimation(
      begin: 0.36,
      end: 0.72,
      curve: AppAnimationCurve.entrance,
    );

    _loadingAnimation = _createAnimation(
      begin: 0.16,
      end: 1.0,
      curve: AppAnimationCurve.standard,
    );
    _brandSlideAnimation = _brandAnimation.drive(
      Tween<Offset>(begin: const Offset(0, 0.35), end: Offset.zero),
    );

    _sloganSlideAnimation = _sloganAnimation.drive(
      Tween<Offset>(begin: const Offset(0, 0.25), end: Offset.zero),
    );

    _controller.addStatusListener(_handleAnimationStatus);
  }

  Animation<double> _createAnimation({
    required double begin,
    required double end,
    required Curve curve,
  }) {
    return _controller.drive(
      CurveTween(curve: Interval(begin, end, curve: curve)),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    if (_hasStarted) {
      if (areAnimationsDisabled && !_hasNavigated) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || _hasNavigated) return;

          if (MediaQuery.disableAnimationsOf(context)) {
            _controller.value = 1.0;
          }
        });
      }

      return;
    }

    _hasStarted = true;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }

      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = 1;
      } else {
        _controller.forward();
      }
    });
  }

  // Animasyon tamamlandığında

  void _handleAnimationStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed) {
      _navigateToNextPage();
    }
  }

  void _navigateToNextPage() {
    if (!mounted || _hasNavigated) {
      return;
    }

    _hasNavigated = true;

    Navigator.of(context).pushReplacement(
      AppPageTransition<void>(page: widget.nextPage, beginOffset: Offset.zero),
    );
  }

  @override
  void dispose() {
    _controller.removeStatusListener(_handleAnimationStatus);

    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Expanded(child: Center(child: _buildBrandContent(context))),
              _buildLoadingContent(context),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // Marka içeriği

  Widget _buildBrandContent(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedSplashLogo(animation: _logoAnimation),
        const SizedBox(height: 28),
        _buildBrandName(context),
        const SizedBox(height: 12),
        _buildSlogan(context),
      ],
    );
  }

  // GymTactX yazısı

  Widget _buildBrandName(BuildContext context) {
    final theme = Theme.of(context);

    return FadeTransition(
      opacity: _brandAnimation,
      child: SlideTransition(
        position: _brandSlideAnimation,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text.rich(
            TextSpan(
              text: _strings.brandName,
              children: [
                TextSpan(
                  text: _strings.brandAccent,
                  style: TextStyle(color: theme.colorScheme.primary),
                ),
              ],
            ),
            style: theme.textTheme.headlineLarge?.copyWith(
              fontSize: 42,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: -1.5,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  // Slogan

  Widget _buildSlogan(BuildContext context) {
    final theme = Theme.of(context);

    return FadeTransition(
      opacity: _sloganAnimation,
      child: SlideTransition(
        position: _sloganSlideAnimation,
        child: Text(
          _strings.slogan.toUpperCase(),
          textAlign: TextAlign.center,
          style: theme.textTheme.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 3,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  // Yükleme alanı

  Widget _buildLoadingContent(BuildContext context) {
    final theme = Theme.of(context);

    return FadeTransition(
      opacity: _sloganAnimation,
      child: Column(
        children: [
          SplashLoadingIndicator(animation: _loadingAnimation),
          const SizedBox(height: 14),
          Text(
            _strings.splashLoading,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }
}
