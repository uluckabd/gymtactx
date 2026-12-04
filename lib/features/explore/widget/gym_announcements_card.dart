import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';
import '../model/gym_announcement.dart';

class GymAnnouncementsCard extends StatefulWidget {
  const GymAnnouncementsCard({
    super.key,
    required this.announcements,
    required this.gymName,
    required this.hasGymMembership,
  });

  final List<GymAnnouncement> announcements;
  final String gymName;
  final bool hasGymMembership;

  @override
  State<GymAnnouncementsCard> createState() => _GymAnnouncementsCardState();
}

class _GymAnnouncementsCardState extends State<GymAnnouncementsCard> {
  final AppStrings _strings = const AppStrings();

  final PageController _pageController = PageController();

  final double _sliderHeight = 340;

  int _currentIndex = 0;

  @override
  void didUpdateWidget(covariant GymAnnouncementsCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_currentIndex >= widget.announcements.length) {
      _currentIndex = 0;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_pageController.hasClients ||
            widget.announcements.isEmpty || !widget.hasGymMembership) {
          return;
        }
        _pageController.jumpToPage(0);
      });
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),
        const SizedBox(height: 12),
        if (!widget.hasGymMembership)
          _buildEmptyState(
            icon: Icons.business_rounded,
            title: _strings.noGymMembership,
            description: _strings.noGymMembershipDescription,
          )
        else if (widget.announcements.isEmpty)
          _buildEmptyState(
            icon: Icons.newspaper_rounded,
            title: _strings.noGymAnnouncements,
          )
        else ...[
          _buildSlider(),
          if (widget.announcements.length > 1) ...[
            const SizedBox(height: 12),
            _buildSliderIndicators(),
          ],
        ],
      ],
    );
  }

  Widget _buildHeader() {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.gymNews,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        if (widget.hasGymMembership)
          Flexible(
            child: Text(
              widget.gymName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSlider() {
    return SizedBox(
      height: _sliderHeight,
      child: PageView.builder(
        controller: _pageController,
        itemCount: widget.announcements.length,
        onPageChanged: _onPageChanged,
        itemBuilder: (context, index) {
          final card = Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: _AnnouncementCard(announcement: widget.announcements[index]),
          );

          if (MediaQuery.disableAnimationsOf(context)) {
            return card;
          }

          return AnimatedBuilder(
            animation: _pageController,
            child: card,
            builder: (context, child) {
              final page = _pageController.hasClients &&
                      _pageController.position.hasContentDimensions
                  ? _pageController.page ?? _currentIndex.toDouble()
                  : _currentIndex.toDouble();
              final distance = (page - index).abs().clamp(0.0, 1.0);

              return Transform.scale(
                scale: 1.0 - distance * 0.04,
                child: child,
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildSliderIndicators() {
    final theme = Theme.of(context);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppAnimationDuration.navigation;

    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        children: List.generate(widget.announcements.length, (index) {
          final bool isActive = index == _currentIndex;

          return Semantics(
            button: true,
            selected: isActive,
            label: '${index + 1} / ${widget.announcements.length}',
            child: ScaleTapAnimation(
              pressedScale: 0.90,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _animateToPage(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
                  child: AnimatedContainer(
                    duration: duration,
                    curve: AppAnimationCurve.smooth,
                    width: isActive ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: isActive
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    String? description,
  }) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        children: [
          Icon(icon, size: 42, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          if (description != null) ...[
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  void _animateToPage(int index) {
    if (!_pageController.hasClients ||
        index < 0 || index >= widget.announcements.length) {
      return;
    }

    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(index);
      return;
    }

    _pageController.animateToPage(
      index,
      duration: AppAnimationDuration.pageTransition,
      curve: AppAnimationCurve.smooth,
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  const _AnnouncementCard({required this.announcement});

  final GymAnnouncement announcement;

  final double _imageHeight = 150;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildAnnouncementImage(context),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAnnouncementInformation(context),
                  const SizedBox(height: 10),
                  _buildTitle(context),
                  const SizedBox(height: 8),
                  _buildContent(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnnouncementImage(BuildContext context) {
    final String? imagePath = announcement.imagePath;

    if (imagePath == null || imagePath.isEmpty) {
      return _buildPlaceholderImage(context);
    }

    return Image.asset(
      imagePath,
      width: double.infinity,
      height: _imageHeight,
      fit: BoxFit.cover,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded || MediaQuery.disableAnimationsOf(context)) {
          return child;
        }

        return AnimatedOpacity(
          opacity: frame == null ? 0.0 : 1.0,
          duration: AppAnimationDuration.cardEntrance,
          curve: AppAnimationCurve.entrance,
          child: child,
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return _buildPlaceholderImage(context);
      },
    );
  }

  Widget _buildPlaceholderImage(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      height: _imageHeight,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.20),
            theme.colorScheme.surface,
          ],
        ),
      ),
      child: Center(
        child: Icon(
          _announcementIcon,
          color: theme.colorScheme.primary,
          size: 64,
        ),
      ),
    );
  }

  Widget _buildAnnouncementInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            announcement.type.title.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          _formatDate(announcement.publishedAt),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildTitle(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      announcement.title,
      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  Widget _buildContent(BuildContext context) {
    final theme = Theme.of(context);

    return Text(
      announcement.content,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        height: 1.5,
      ),
    );
  }

  IconData get _announcementIcon {
    switch (announcement.type) {
      case GymAnnouncementType.general:
        return Icons.campaign_rounded;

      case GymAnnouncementType.equipment:
        return Icons.fitness_center_rounded;

      case GymAnnouncementType.event:
        return Icons.groups_rounded;

      case GymAnnouncementType.maintenance:
        return Icons.build_rounded;

      case GymAnnouncementType.campaign:
        return Icons.local_offer_rounded;

      case GymAnnouncementType.important:
        return Icons.notifications_active_rounded;
    }
  }

  String _formatDate(DateTime date) {
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');

    return '$day.$month.${date.year}';
  }
}
