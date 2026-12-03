import 'package:flutter/material.dart';
import 'package:gymtactx/features/home/controller/gym_feedback_controller.dart';
import 'package:gymtactx/features/home/model/gym_feedback.dart';
import 'package:gymtactx/features/home/view/gym_feedback_history_page.dart';
import 'package:gymtactx/features/home/view/gym_feedback_page.dart';
import 'package:gymtactx/features/home/widget/gym_conditions_card.dart';
import 'package:gymtactx/features/home/widget/gym_feedback_card.dart';
import 'package:gymtactx/features/home/widget/gym_occupancy_forecast_card.dart';
import 'package:gymtactx/features/home/widget/live_usage_card.dart';
import 'package:gymtactx/features/home/widget/smart_progress_card.dart';
import 'package:gymtactx/features/notifications/widget/notification_bell.dart';
import '../../product/animation/fade_slide_animation.dart';
import '../../product/animation/app_animation_duration.dart';

import '../../product/language/app_strings.dart';
import 'data/home_mock_data.dart';
import 'widget/home_header.dart';
import 'widget/gym_occupancy_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.memberName = '',
    this.memberId = HomeMockData.demoMemberId,
    this.gymId = HomeMockData.demoGymId,
    this.profileImagePath,
    this.onProfileTap,
    this.onNotificationsTap,
  });

  final String memberName;
  final String? memberId;
  final String? gymId;
  final String? profileImagePath;

  final VoidCallback? onProfileTap;
  final VoidCallback? onNotificationsTap;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with AutomaticKeepAliveClientMixin {
  final AppStrings _strings = const AppStrings();
  final HomeMockData _mockData = const HomeMockData();
  final GymFeedbackController _feedbackController =
      GymFeedbackController.instance;

  final double _pagePadding = 16;
  final double _sectionSpacing = 20;

  @override
  bool get wantKeepAlive => true;

  bool get _hasGymMembership =>
      widget.gymId != null && widget.gymId!.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      appBar: _buildAppBar(),
      body: SafeArea(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.all(_pagePadding),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildAnimatedSection(
                    id: 'header',
                    index: 0,
                    child: _buildHomeHeader(),
                  ),

                  SizedBox(height: _sectionSpacing),

                  if (_hasGymMembership) ...[
                    _buildAnimatedSection(
                      id: 'occupancy',
                      index: 1,
                      child: _buildGymOccupancySection(),
                    ),

                    SizedBox(height: _sectionSpacing),

                    _buildAnimatedSection(
                      id: 'forecast',
                      index: 2,
                      child: _buildOccupancyForecastSection(),
                    ),

                    SizedBox(height: _sectionSpacing),

                    _buildAnimatedSection(
                      id: 'live_usage',
                      index: 3,
                      child: _buildLiveUsageSection(),
                    ),

                    SizedBox(height: _sectionSpacing),
                  ] else ...[
                    _buildAnimatedSection(
                      id: 'no_membership',
                      index: 1,
                      child: _buildNoGymMembership(),
                    ),

                    SizedBox(height: _sectionSpacing),
                  ],

                  _buildAnimatedSection(
                    id: 'smart_progress',
                    index: _hasGymMembership ? 4 : 2,
                    child: _buildSmartProgressSection(),
                  ),

                  if (_hasGymMembership) ...[
                    SizedBox(height: _sectionSpacing),

                    _buildAnimatedSection(
                      id: 'gym_conditions',
                      index: 5,
                      child: _buildGymConditionsSection(),
                    ),

                    SizedBox(height: _sectionSpacing),

                    _buildAnimatedSection(
                      id: 'gym_feedback',
                      index: 6,
                      child: _buildGymFeedbackSection(),
                    ),
                  ],
                ]),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 50)),
          ],
        ),
      ),
    );
  }

  Widget _buildAnimatedSection({
    required String id,
    required int index,
    required Widget child,
  }) {
    return _HomeAnimatedSection(
      key: ValueKey(id),
      delay: AppAnimationDuration.staggerInterval * index,
      child: child,
    );
  }

  @override
  void initState() {
    super.initState();

    _feedbackController.initialize(
      gymId: widget.gymId,
      memberId: widget.memberId,
    );
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.gymId != widget.gymId ||
        oldWidget.memberId != widget.memberId) {
      _feedbackController.initialize(
        gymId: widget.gymId,
        memberId: widget.memberId,
      );
    }
  }

  Widget _buildGymFeedbackSection() {
    return GymFeedbackCard(
      gymId: widget.gymId,
      memberId: widget.memberId,
      onCategorySelected: _openFeedbackPage,
      onHistoryTap: _openFeedbackHistory,
    );
  }

  Future<void> _openFeedbackPage(GymFeedbackCategory category) async {
    final String? gymId = widget.gymId;
    final String? memberId = widget.memberId;

    if (gymId == null ||
        gymId.isEmpty ||
        memberId == null ||
        memberId.isEmpty) {
      _showFeedbackAccountWarning();
      return;
    }

    final occupancy = _mockData.getGymOccupancy(gymId);

    final bool? isCreated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (context) {
          return GymFeedbackPage(
            gymId: gymId,
            gymName: occupancy?.gymName ?? gymId,
            memberId: memberId,
            category: category,
          );
        },
      ),
    );

    if (!mounted || isCreated != true) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(_strings.feedbackSavedLocally)));
  }

  void _openFeedbackHistory() {
    final String? gymId = widget.gymId;
    final String? memberId = widget.memberId;

    if (gymId == null ||
        gymId.isEmpty ||
        memberId == null ||
        memberId.isEmpty) {
      _showFeedbackAccountWarning();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) {
          return GymFeedbackHistoryPage(gymId: gymId, memberId: memberId);
        },
      ),
    );
  }

  void _showFeedbackAccountWarning() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(_strings.feedbackAccountRequired)));
  }

  // AppBar

  AppBar _buildAppBar() {
    final theme = Theme.of(context);

    return AppBar(
      leading: Icon(
        Icons.bolt_rounded,
        size: 30,
        color: theme.colorScheme.primary,
      ),
      title: _buildAppTitle(),
      centerTitle: true,
      actions: [
        NotificationBell(onTap: widget.onNotificationsTap),
        const SizedBox(width: 6),
      ],
    );
  }

  Widget _buildAppTitle() {
    final theme = Theme.of(context);

    return Text.rich(
      TextSpan(
        text: 'GymTact',
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
        children: [
          TextSpan(
            text: 'X',
            style: TextStyle(color: theme.colorScheme.primary),
          ),
        ],
      ),
    );
  }

  // Karşılama alanı

  Widget _buildHomeHeader() {
    return HomeHeader(
      memberName: widget.memberName,
      date: DateTime.now(),
      profileImagePath: widget.profileImagePath,
      onProfileTap: () {
        widget.onProfileTap?.call();
      },
    );
  }

  // 1. Anlık salon yoğunluğu

  Widget _buildGymOccupancySection() {
    return GymOccupancyCard(
      occupancy: _mockData.getGymOccupancy(widget.gymId),
      isDemo: true,
    );
  }

  // 2. Saatlik yoğunluk tahmini

  Widget _buildOccupancyForecastSection() {
    return GymOccupancyForecastCard(
      forecasts: _mockData.getOccupancyForecasts(widget.gymId),
      isDemo: true,
    );
  }

  // 3. Anlık hareket ve ekipman kullanımı

  Widget _buildLiveUsageSection() {
    final occupancy = _mockData.getGymOccupancy(widget.gymId);

    return LiveUsageCard(
      exercises: _mockData.getLiveExerciseUsage(widget.gymId),
      equipment: _mockData.getLiveEquipmentUsage(widget.gymId),
      totalPeople: occupancy?.currentPeople ?? 0,
      suggestion: _mockData.getLiveUsageSuggestion(widget.gymId),
      isDemo: true,
    );
  }

  // 4. Akıllı gelişim analizi

  Widget _buildSmartProgressSection() {
    return SmartProgressCard(
      analysis: _mockData.getSmartProgressAnalysis(widget.memberId),
      isDemo: true,
    );
  }

  // 5. Salon koşulları

  Widget _buildGymConditionsSection() {
    return GymConditionsCard(
      conditions: _mockData.getGymConditions(widget.gymId),
      isDemo: true,
    );
  }

  // Salon üyeliği bulunmayan kullanıcılar

  Widget _buildNoGymMembership() {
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
          Icon(
            Icons.business_outlined,
            size: 48,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 16),
          Text(
            _strings.noGymMembership,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _strings.noGymMembershipDescription,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// Geçici bölüm kartı

class _HomeSectionPlaceholder extends StatelessWidget {
  const _HomeSectionPlaceholder({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      height: 110,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 30, color: theme.colorScheme.primary),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeAnimatedSection extends StatefulWidget {
  const _HomeAnimatedSection({
    super.key,
    required this.child,
    required this.delay,
  });

  final Widget child;
  final Duration delay;

  @override
  State<_HomeAnimatedSection> createState() => _HomeAnimatedSectionState();
}

class _HomeAnimatedSectionState extends State<_HomeAnimatedSection>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return FadeSlideAnimation(delay: widget.delay, child: widget.child);
  }
}
