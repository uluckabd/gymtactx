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
  late _HomeGymDemoData _gymData;
  late _HomeMemberDemoData _memberData;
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
                delegate: _buildSectionDelegate(),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 50)),
          ],
        ),
      ),
    );
  }

  SliverChildBuilderDelegate _buildSectionDelegate() {
    final sections = <_HomeSection>[
      _HomeSection.header,
      if (_hasGymMembership) ...[
        _HomeSection.occupancy,
        _HomeSection.forecast,
        _HomeSection.liveUsage,
      ] else
        _HomeSection.noMembership,
      _HomeSection.smartProgress,
      if (_hasGymMembership) ...[
        _HomeSection.gymConditions,
        _HomeSection.gymFeedback,
      ],
    ];

    return SliverChildBuilderDelegate(
      (context, index) {
        final section = sections[index];

        return _HomeAnimatedSection(
          key: ValueKey(section),
          delay: AppAnimationDuration.staggerInterval * index,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: index == sections.length - 1 ? 0 : _sectionSpacing,
            ),
            child: _buildSection(section),
          ),
        );
      },
      childCount: sections.length,
      findChildIndexCallback: (key) {
        if (key is! ValueKey<_HomeSection>) return null;
        final index = sections.indexOf(key.value);
        return index < 0 ? null : index;
      },
    );
  }

  Widget _buildSection(_HomeSection section) {
    switch (section) {
      case _HomeSection.header:
        return _buildHomeHeader();
      case _HomeSection.occupancy:
        return _buildGymOccupancySection();
      case _HomeSection.forecast:
        return _buildOccupancyForecastSection();
      case _HomeSection.liveUsage:
        return _buildLiveUsageSection();
      case _HomeSection.noMembership:
        return _buildNoGymMembership();
      case _HomeSection.smartProgress:
        return _buildSmartProgressSection();
      case _HomeSection.gymConditions:
        return _buildGymConditionsSection();
      case _HomeSection.gymFeedback:
        return _buildGymFeedbackSection();
    }
  }

  @override
  void initState() {
    super.initState();

    _gymData = _HomeGymDemoData(widget.gymId);
    _memberData = _HomeMemberDemoData(widget.memberId);

    _feedbackController.initialize(
      gymId: widget.gymId,
      memberId: widget.memberId,
    );
  }

  @override
  void didUpdateWidget(covariant HomePage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.gymId != widget.gymId) {
      _gymData = _HomeGymDemoData(widget.gymId);
    }
    if (oldWidget.memberId != widget.memberId) {
      _memberData = _HomeMemberDemoData(widget.memberId);
    }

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

    final occupancy = _gymData.occupancy;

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
      occupancy: _gymData.occupancy,
      isDemo: true,
    );
  }

  // 2. Saatlik yoğunluk tahmini

  Widget _buildOccupancyForecastSection() {
    return GymOccupancyForecastCard(
      forecasts: _gymData.forecasts,
      isDemo: true,
    );
  }

  // 3. Anlık hareket ve ekipman kullanımı

  Widget _buildLiveUsageSection() {
    final occupancy = _gymData.occupancy;

    return LiveUsageCard(
      exercises: _gymData.exercises,
      equipment: _gymData.equipment,
      totalPeople: occupancy?.currentPeople ?? 0,
      suggestion: _gymData.suggestion,
      isDemo: true,
    );
  }

  // 4. Akıllı gelişim analizi

  Widget _buildSmartProgressSection() {
    return SmartProgressCard(
      analysis: _memberData.analysis,
      isDemo: true,
    );
  }

  // 5. Salon koşulları

  Widget _buildGymConditionsSection() {
    return GymConditionsCard(
      conditions: _gymData.conditions,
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

enum _HomeSection {
  header,
  occupancy,
  forecast,
  liveUsage,
  noMembership,
  smartProgress,
  gymConditions,
  gymFeedback,
}

// Sadece demo verileri için: ilk kullanımda hesapla, aynı kimlikte yeniden kullan.
// Gerçek API verilerinde güncellik ve yenileme politikası ayrıca yönetilecek.
class _HomeGymDemoData {
  _HomeGymDemoData(this.gymId);

  final String? gymId;
  final HomeMockData _mockData = const HomeMockData();

  late final occupancy = _mockData.getGymOccupancy(gymId);
  late final forecasts = _mockData.getOccupancyForecasts(gymId);
  late final exercises = _mockData.getLiveExerciseUsage(gymId);
  late final equipment = _mockData.getLiveEquipmentUsage(gymId);
  late final suggestion = _mockData.getLiveUsageSuggestion(gymId);
  late final conditions = _mockData.getGymConditions(gymId);
}

class _HomeMemberDemoData {
  _HomeMemberDemoData(this.memberId);

  final String? memberId;
  final HomeMockData _mockData = const HomeMockData();

  late final analysis = _mockData.getSmartProgressAnalysis(memberId);
}

// Animasyon durumunu ve kartların yerel durumunu koruyan bölüm.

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
