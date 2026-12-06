import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';

import '../../../product/widgets/profile_card_image.dart';

enum ProfileCardType { horizontal, vertical }

class ProfileNavigationCard extends StatelessWidget {
  const ProfileNavigationCard({
    super.key,
    required this.title,
    required this.description,
    required this.imageName,
    required this.icon,
    required this.onTap,
    required this.type,
    this.actionText,
  });

  final String title;
  final String description;
  final String imageName;
  final IconData icon;
  final VoidCallback onTap;
  final ProfileCardType type;
  final String? actionText;

  final double _radius = 16;
  final double _padding = 12;
  final double _horizontalHeight = 150;
  final double _verticalImageHeight = 110;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.onSurface.withValues(alpha: 0.055),
      shape: _buildCardShape(context),
      child: InkWell(onTap: onTap, child: _buildContent(context)),
    );
  }

  RoundedRectangleBorder _buildCardShape(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(_radius),
      side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.25)),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (type) {
      case ProfileCardType.horizontal:
        return _buildHorizontalCard(context);

      case ProfileCardType.vertical:
        return _buildVerticalCard(context);
    }
  }

  // Yatay kart tasarımı

  Widget _buildHorizontalCard(BuildContext context) {
    return SizedBox(
      height: _horizontalHeight,
      child: Row(
        children: [
          Expanded(flex: 6, child: _buildHorizontalInformation(context)),
          Expanded(flex: 5, child: _buildImage()),
        ],
      ),
    );
  }

  Widget _buildHorizontalInformation(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.all(_padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildAnimatedIcon(context),
          const SizedBox(height: 8),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textTheme.bodySmall,
          ),
          if (actionText != null) ...[
            const SizedBox(height: 10),
            _buildActionText(context),
          ],
        ],
      ),
    );
  }

  Widget _buildActionText(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Flexible(
          child: Text(
            actionText!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(color: colorScheme.primary),
          ),
        ),
        const SizedBox(width: 4),
        _buildAnimatedArrow(context, size: 16),
      ],
    );
  }

  // Dikey kart tasarımı

  Widget _buildVerticalCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(height: _verticalImageHeight, child: _buildImage()),
        _buildVerticalInformation(context),
      ],
    );
  }

  Widget _buildVerticalInformation(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(_padding),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildVerticalTitle(context),
          const SizedBox(height: 6),
          SizedBox(
            height: 34,
            child: Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalTitle(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(width: 4),
        Icon(
          Icons.arrow_outward,
          size: 16,
          color: Theme.of(context).colorScheme.primary,
        ),
      ],
    );
  }

  // Kart görseli

  Widget _buildImage() {
    return Builder(
      builder: (context) {
        final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

        return ClipRect(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(
              begin: areAnimationsDisabled ? 1.0 : 1.08,
              end: 1.0,
            ),
            duration: areAnimationsDisabled
                ? Duration.zero
                : AppAnimationDuration.achievement,
            curve: AppAnimationCurve.smooth,
            builder: (context, scale, child) {
              return Transform.scale(scale: scale, child: child);
            },
            child: SizedBox.expand(
              child: ProfileCardImage(name: imageName, fit: BoxFit.cover),
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimatedIcon(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: areAnimationsDisabled ? 1.0 : 0.65, end: 1.0),
      duration: areAnimationsDisabled ? Duration.zero : AppAnimationDuration.slow,
      curve: AppAnimationCurve.softBounce,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Icon(icon, color: colorScheme.primary, size: 24),
    );
  }

  Widget _buildAnimatedArrow(BuildContext context, {required double size}) {
    final colorScheme = Theme.of(context).colorScheme;

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: areAnimationsDisabled ? 0.0 : -5.0, end: 0.0),
      duration: areAnimationsDisabled ? Duration.zero : AppAnimationDuration.slow,
      curve: AppAnimationCurve.smooth,
      builder: (context, offset, child) {
        return Transform.translate(
          offset: Offset(offset, -offset),
          child: child,
        );
      },
      child: Icon(Icons.arrow_outward, size: size, color: colorScheme.primary),
    );
  }
}
