import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';
import '../model/achievement.dart';
import '../widget/achievement_badge.dart';

class AchievementsPage extends StatefulWidget {
  const AchievementsPage({super.key});

  @override
  State<AchievementsPage> createState() => _AchievementsPageState();
}

class _AchievementsPageState extends State<AchievementsPage> {
  final _strings = const AppStrings();

  final double _horizontalPadding = 16;
  final double _sectionSpacing = 20;
  final double _itemSpacing = 12;

  final _selectedFilter = ValueNotifier<AchievementFilter>(
    AchievementFilter.all,
  );

  late final List<Achievement> _achievements;
  late final Map<AchievementFilter, List<Achievement>> _filteredAchievements;
  late final Map<AchievementFilter, Map<Key, int>> _achievementIndices;
  late final int _earnedCount;
  late final Achievement? _latestAchievement;
  bool _isAchievementSheetOpen = false;

  @override
  void initState() {
    super.initState();
    _achievements = List<Achievement>.unmodifiable(_createSampleAchievements());
    _prepareAchievements();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: _buildAppBar(), body: _buildBody());
  }

  AppBar _buildAppBar() {
    return AppBar(title: Text(_strings.myAchievements));
  }

  Widget _buildBody() {
    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              _horizontalPadding,
              _horizontalPadding,
              _horizontalPadding,
              _itemSpacing,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FadeSlideAnimation(child: _buildSummary()),
                  SizedBox(height: _sectionSpacing),
                  FadeSlideAnimation(
                    delay: AppAnimationDuration.staggerInterval,
                    child: _buildLatestAchievement(),
                  ),
                  SizedBox(height: _sectionSpacing),
                  FadeSlideAnimation(
                    delay: AppAnimationDuration.staggerInterval * 2,
                    child: _buildSectionTitle(_strings.badgeCollection),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              _horizontalPadding,
              0,
              _horizontalPadding,
              _horizontalPadding,
            ),
            sliver: _buildCollection(),
          ),
        ],
      ),
    );
  }

  // Başarı özeti

  Widget _buildSummary() {
    return _AchievementSummaryCard(
      earnedCount: _earnedCount,
      totalCount: _achievements.length,
      bestStreak: 18,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: Theme.of(context).textTheme.titleLarge);
  }

  // Son kazanılan rozet

  Widget _buildLatestAchievement() {
    final Achievement? achievement = _latestAchievement;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitle(_strings.latestAchievement),
        SizedBox(height: _itemSpacing),
        if (achievement == null)
          _AchievementCard(
            child: Text(_strings.noAchievements, textAlign: TextAlign.center),
          )
        else
          _LatestAchievementCard(
            achievement: achievement,
            onTap: () => _handleAchievementTap(achievement),
          ),
      ],
    );
  }

  // Rozet koleksiyonu

  Widget _buildCollection() {
    return ValueListenableBuilder<AchievementFilter>(
      valueListenable: _selectedFilter,
      builder: (context, filter, child) {
        final achievements = _filteredAchievements[filter]!;

        return SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: FadeSlideAnimation(
                delay: AppAnimationDuration.staggerInterval * 3,
                child: _AchievementFilterBar(
                  selectedFilter: filter,
                  onChanged: _handleFilterChanged,
                ),
              ),
            ),
            SliverToBoxAdapter(child: SizedBox(height: _itemSpacing)),
            _buildAchievementGrid(achievements, _achievementIndices[filter]!),
          ],
        );
      },
    );
  }

  Widget _buildAchievementGrid(
    List<Achievement> achievements,
    Map<Key, int> achievementIndices,
  ) {
    if (achievements.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(_sectionSpacing),
          child: Text(
            _strings.noMatchingAchievements,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: _itemSpacing,
        mainAxisSpacing: _itemSpacing,
        childAspectRatio: 0.65,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final achievement = achievements[index];

          return FadeSlideAnimation(
            key: ValueKey(achievement.id),
            delay:
                AppAnimationDuration.staggerInterval * (index > 3 ? 3 : index),
            child: _AchievementGridItem(
              achievement: achievement,
              onTap: () => _handleAchievementTap(achievement),
            ),
          );
        },
        childCount: achievements.length,
        findChildIndexCallback: (key) => achievementIndices[key],
      ),
    );
  }

  // Filtreleme işlemleri

  void _handleFilterChanged(AchievementFilter filter) {
    _selectedFilter.value = filter;
  }

  // Sabit demo verileri için filtreleri ve özet bilgilerini bir kez hazırla.
  void _prepareAchievements() {
    final earned = <Achievement>[];
    final locked = <Achievement>[];
    Achievement? latest;

    for (final achievement in _achievements) {
      if (!achievement.isEarned) {
        locked.add(achievement);
        continue;
      }

      earned.add(achievement);
      final date = achievement.earnedDate;
      if (date != null &&
          (latest == null || date.isAfter(latest.earnedDate!))) {
        latest = achievement;
      }
    }

    _earnedCount = earned.length;
    _latestAchievement = latest;
    _filteredAchievements = {
      AchievementFilter.all: _achievements,
      AchievementFilter.earned: List<Achievement>.unmodifiable(earned),
      AchievementFilter.locked: List<Achievement>.unmodifiable(locked),
    };

    _achievementIndices = {
      for (final entry in _filteredAchievements.entries)
        entry.key: <Key, int>{
          for (int index = 0; index < entry.value.length; index++)
            ValueKey(entry.value[index].id): index,
        },
    };
  }

  // Rozet detay paneli

  Future<void> _handleAchievementTap(Achievement achievement) async {
    if (!mounted || _isAchievementSheetOpen) return;

    _isAchievementSheetOpen = true;

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) {
          return _AchievementDetailSheet(achievement: achievement);
        },
      );
    } finally {
      _isAchievementSheetOpen = false;
    }
  }

  // Geçici rozet verileri

  List<Achievement> _createSampleAchievements() {
    return [
      Achievement(
        id: 'first_step',
        name: _strings.firstStep,
        description: _strings.firstStepDescription,
        type: AchievementType.workout,
        tier: AchievementTier.bronze,
        target: 1,
        currentValue: 56,
        earnedDate: DateTime(2026, 8, 10),
      ),
      Achievement(
        id: 'consistent',
        name: _strings.consistent,
        description: _strings.consistentDescription,
        type: AchievementType.streak,
        tier: AchievementTier.silver,
        target: 7,
        currentValue: 18,
        earnedDate: DateTime(2026, 8, 25),
      ),
      Achievement(
        id: 'discipline',
        name: _strings.discipline,
        description: _strings.disciplineDescription,
        type: AchievementType.streak,
        tier: AchievementTier.gold,
        target: 30,
        currentValue: 18,
      ),
      Achievement(
        id: 'bronze_athlete',
        name: _strings.bronzeAthlete,
        description: _strings.bronzeAthleteDescription,
        type: AchievementType.workout,
        tier: AchievementTier.bronze,
        target: 25,
        currentValue: 56,
        earnedDate: DateTime(2026, 9, 20),
      ),
      Achievement(
        id: 'silver_athlete',
        name: _strings.silverAthlete,
        description: _strings.silverAthleteDescription,
        type: AchievementType.workout,
        tier: AchievementTier.silver,
        target: 50,
        currentValue: 56,
        earnedDate: DateTime(2026, 11, 15),
      ),
      Achievement(
        id: 'gold_athlete',
        name: _strings.goldAthlete,
        description: _strings.goldAthleteDescription,
        type: AchievementType.workout,
        tier: AchievementTier.gold,
        target: 100,
        currentValue: 56,
      ),
      Achievement(
        id: 'new_record',
        name: _strings.newRecord,
        description: _strings.newRecordDescription,
        type: AchievementType.personalRecord,
        tier: AchievementTier.bronze,
        target: 1,
        currentValue: 10,
        earnedDate: DateTime(2026, 9, 5),
      ),
      Achievement(
        id: 'break_limits',
        name: _strings.breakLimits,
        description: _strings.breakLimitsDescription,
        type: AchievementType.personalRecord,
        tier: AchievementTier.gold,
        target: 10,
        currentValue: 10,
        earnedDate: DateTime(2026, 11, 28),
      ),
      Achievement(
        id: 'marathoner',
        name: _strings.marathoner,
        description: _strings.marathonerDescription,
        type: AchievementType.workoutDuration,
        tier: AchievementTier.gold,
        target: 50,
        currentValue: 32,
      ),
      Achievement(
        id: 'transformation_started',
        name: _strings.transformationStarted,
        description: _strings.transformationStartedDescription,
        type: AchievementType.bodyMeasurement,
        tier: AchievementTier.bronze,
        target: 1,
        currentValue: 1,
        earnedDate: DateTime(2026, 8, 12),
      ),
      Achievement(
        id: 'goal_hunter',
        name: _strings.goalHunter,
        description: _strings.goalHunterDescription,
        type: AchievementType.personalGoal,
        tier: AchievementTier.silver,
        target: 1,
        currentValue: 0,
      ),
      Achievement(
        id: 'legend',
        name: _strings.legend,
        description: _strings.legendDescription,
        type: AchievementType.workout,
        tier: AchievementTier.platinum,
        target: 365,
        currentValue: 56,
      ),
    ];
  }

  @override
  void dispose() {
    _selectedFilter.dispose();
    super.dispose();
  }
}

// Başarı özet kartı

class _AchievementSummaryCard extends StatelessWidget {
  const _AchievementSummaryCard({
    required this.earnedCount,
    required this.totalCount,
    required this.bestStreak,
  });

  final int earnedCount;
  final int totalCount;
  final int bestStreak;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return _AchievementCard(
      child: Column(
        children: [
          _buildSummary(context),
          const Divider(height: 32),
          _buildStatistics(),
        ],
      ),
    );
  }

  Widget _buildSummary(BuildContext context) {
    return Row(
      children: [
        _AchievementProgressRing(progress: _progress),
        const SizedBox(width: 16),
        Expanded(child: _buildSummaryText(context)),
      ],
    );
  }

  Widget _buildSummaryText(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(_strings.achievementProgress, style: textTheme.bodySmall),
        const SizedBox(height: 6),
        _AnimatedAchievementCount(
          value: earnedCount,
          suffix: ' / $totalCount',
          style: textTheme.headlineLarge,
        ),
        Text(_strings.badgesEarned, style: textTheme.titleSmall),
        const SizedBox(height: 8),
        Text(_strings.achievementMotivation, style: textTheme.bodySmall),
      ],
    );
  }

  Widget _buildStatistics() {
    return Row(
      children: [
        Expanded(
          child: _AchievementStatistic(
            icon: Icons.emoji_events_outlined,
            value: earnedCount,
            title: _strings.earned,
          ),
        ),
        Expanded(
          child: _AchievementStatistic(
            icon: Icons.lock_outline,
            value: totalCount - earnedCount,
            title: _strings.locked,
          ),
        ),
        Expanded(
          child: _AchievementStatistic(
            icon: Icons.local_fire_department_outlined,
            value: bestStreak,
            title: _strings.bestStreak,
          ),
        ),
      ],
    );
  }

  double get _progress {
    if (totalCount == 0) {
      return 0;
    }

    return earnedCount / totalCount;
  }
}

// Animasyonlu başarı ilerleme halkası

class _AchievementProgressRing extends StatelessWidget {
  const _AchievementProgressRing({required this.progress});

  final double progress;

  final double _size = 108;
  final double _strokeWidth = 7;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress),
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.progress,
      curve: AppAnimationCurve.entrance,
      builder: (context, value, child) {
        return SizedBox.square(
          dimension: _size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CircularProgressIndicator(
                  value: value,
                  strokeWidth: _strokeWidth,
                  strokeCap: StrokeCap.round,
                  color: colorScheme.primary,
                  backgroundColor: colorScheme.outline.withValues(alpha: 0.25),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.emoji_events_outlined,
                    color: colorScheme.primary,
                    size: 36,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '%${(value * 100).round()}',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

// Başarı istatistikleri

class _AchievementStatistic extends StatelessWidget {
  const _AchievementStatistic({
    required this.icon,
    required this.value,
    required this.title,
  });

  final IconData icon;
  final int value;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        _AnimatedAchievementCount(
          value: value,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 4),
        Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

// Son kazanılan rozet kartı

class _LatestAchievementCard extends StatelessWidget {
  const _LatestAchievementCard({
    required this.achievement,
    required this.onTap,
  });

  final Achievement achievement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _AchievementCard(
      isHighlighted: true,
      onTap: onTap,
      child: Row(
        children: [
          AchievementBadge(achievement: achievement, size: 72),
          const SizedBox(width: 12),
          Expanded(child: _buildInformation(context)),
          Icon(
            Icons.check_circle_outline,
            color: Theme.of(context).colorScheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildInformation(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          achievement.name,
          style: textTheme.titleMedium?.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 6),
        Text(achievement.description, style: textTheme.bodyMedium),
        const SizedBox(height: 6),
        Text(_formattedDate, style: textTheme.bodySmall),
      ],
    );
  }

  String get _formattedDate {
    final DateTime? date = achievement.earnedDate;

    if (date == null) {
      return '';
    }

    return _formatAchievementDate(date);
  }
}

// Filtre seçenekleri

class _AchievementFilterBar extends StatelessWidget {
  const _AchievementFilterBar({
    required this.selectedFilter,
    required this.onChanged,
  });

  final AchievementFilter selectedFilter;
  final ValueChanged<AchievementFilter> onChanged;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: AchievementFilter.values.map((filter) {
        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: _buildFilterButton(context, filter),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildFilterButton(BuildContext context, AchievementFilter filter) {
    final colorScheme = Theme.of(context).colorScheme;
    final bool isSelected = filter == selectedFilter;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : AppAnimationDuration.normal;

    return ScaleTapAnimation(
      pressedScale: 0.94,
      child: AnimatedContainer(
        duration: duration,
        curve: AppAnimationCurve.smooth,
        decoration: BoxDecoration(
          color: isSelected
              ? colorScheme.primary
              : colorScheme.onSurface.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(24),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onChanged(filter),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
              child: AnimatedDefaultTextStyle(
                duration: duration,
                curve: AppAnimationCurve.smooth,
                style: TextStyle(
                  color: isSelected
                      ? colorScheme.onPrimary
                      : colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
                child: Text(
                  _getFilterTitle(filter),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _getFilterTitle(AchievementFilter filter) {
    switch (filter) {
      case AchievementFilter.all:
        return _strings.allAchievements;

      case AchievementFilter.earned:
        return _strings.earned;

      case AchievementFilter.locked:
        return _strings.locked;
    }
  }
}

// Koleksiyondaki tek bir rozet kartı

class _AchievementGridItem extends StatelessWidget {
  const _AchievementGridItem({required this.achievement, required this.onTap});

  final Achievement achievement;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _AchievementCard(
      padding: 8,
      onTap: onTap,
      child: Column(
        children: [
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: AchievementBadge(achievement: achievement, size: 88),
              ),
            ),
          ),
          const SizedBox(height: 6),
          _buildTitle(context),
          const SizedBox(height: 8),
          _buildStatus(context),
        ],
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return SizedBox(
      height: 34,
      child: Center(
        child: Text(
          achievement.name,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelMedium,
        ),
      ),
    );
  }

  Widget _buildStatus(BuildContext context) {
    return SizedBox(
      height: 28,
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppAnimationDuration.normal,
        layoutBuilder: (currentChild, previousChildren) => Stack(
          alignment: Alignment.center,
          fit: StackFit.passthrough,
          children: [
            ...previousChildren,
            if (currentChild != null) currentChild,
          ],
        ),
        child: KeyedSubtree(
          key: ValueKey(achievement.isEarned),
          child: achievement.isEarned
              ? _buildEarnedIcon(context)
              : _buildProgress(context),
        ),
      ),
    );
  }

  Widget _buildEarnedIcon(BuildContext context) {
    return Icon(
      Icons.check_circle_outline,
      size: 22,
      color: Theme.of(context).colorScheme.primary,
    );
  }

  Widget _buildProgress(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _AchievementProgressBar(progress: achievement.progress),
        const SizedBox(height: 6),
        Text(
          '${achievement.currentValue}/${achievement.target}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

// Ortak yatay ilerleme çubuğu

class _AchievementProgressBar extends StatelessWidget {
  const _AchievementProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(
          begin: 0,
          end: progress.clamp(0.0, 1.0).toDouble(),
        ),
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : AppAnimationDuration.progress,
        curve: AppAnimationCurve.entrance,
        builder: (context, value, child) => LinearProgressIndicator(
          value: value,
          minHeight: 5,
          color: colorScheme.primary,
          backgroundColor: colorScheme.outline.withValues(alpha: 0.25),
        ),
      ),
    );
  }
}

// Rozet detay paneli

class _AchievementDetailSheet extends StatelessWidget {
  const _AchievementDetailSheet({required this.achievement});

  final Achievement achievement;
  final _strings = const AppStrings();

  final double _padding = 24;
  final double _sectionSpacing = 16;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(_padding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FadeSlideAnimation(child: _buildHeader(context)),
            SizedBox(height: _sectionSpacing),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 1,
              child: _buildBadge(),
            ),
            SizedBox(height: _sectionSpacing),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 2,
              child: _buildDescription(context),
            ),
            SizedBox(height: _sectionSpacing),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 3,
              child: _buildProgressInformation(context),
            ),
            SizedBox(height: _sectionSpacing),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 4,
              child: _buildStatus(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.achievementDetail,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        ScaleTapAnimation(
          pressedScale: 0.90,
          child: IconButton(
            onPressed: () => Navigator.of(context).pop(),
            icon: const Icon(Icons.close),
          ),
        ),
      ],
    );
  }

  Widget _buildBadge() {
    return Center(child: AchievementBadge(achievement: achievement, size: 150));
  }

  Widget _buildDescription(BuildContext context) {
    return Column(
      children: [
        Text(
          achievement.name,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 10),
        Text(
          achievement.description,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }

  Widget _buildProgressInformation(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: Text(_strings.achievementProgressLabel)),
            Text(
              '${achievement.currentValue.clamp(0, achievement.target)} / ${achievement.target}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 10),
        _AchievementProgressBar(progress: achievement.progress),
        const SizedBox(height: 8),
        Text(
          '%${achievement.progressPercentage}',
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
    );
  }

  Widget _buildStatus(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final Color color = achievement.isEarned
        ? colorScheme.primary
        : colorScheme.onSurfaceVariant;

    return Column(
      children: [
        Icon(
          achievement.isEarned
              ? Icons.check_circle_outline
              : Icons.lock_outline,
          color: color,
          size: 28,
        ),
        const SizedBox(height: 8),
        Text(
          achievement.isEarned
              ? _strings.achievementEarned
              : _strings.achievementLocked,
          style: TextStyle(color: color),
        ),
        if (achievement.isEarned && achievement.earnedDate != null) ...[
          const SizedBox(height: 8),
          Text(
            '${_strings.earnedDate}: '
            '${_formatAchievementDate(achievement.earnedDate!)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

// Sayfaya özel ortak kart

class _AchievementCard extends StatelessWidget {
  const _AchievementCard({
    required this.child,
    this.onTap,
    this.isHighlighted = false,
    this.padding = 16,
  });

  final Widget child;
  final VoidCallback? onTap;
  final bool isHighlighted;
  final double padding;

  final double _radius = 16;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final card = Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: colorScheme.onSurface.withValues(alpha: 0.055),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radius),
        side: BorderSide(
          color: isHighlighted
              ? colorScheme.primary
              : colorScheme.outline.withValues(alpha: 0.25),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: EdgeInsets.all(padding), child: child),
      ),
    );

    return ScaleTapAnimation(
      enabled: onTap != null,
      pressedScale: 0.97,
      child: card,
    );
  }
}

// Sayfaya özel tarih formatlama

String _formatAchievementDate(DateTime date) {
  const strings = AppStrings();

  return '${date.day} '
      '${strings.monthNames[date.month - 1]} '
      '${date.year}';
}

// Başarı sayaçları için ortak bileşen.
class _AnimatedAchievementCount extends StatelessWidget {
  const _AnimatedAchievementCount({
    required this.value,
    required this.style,
    this.suffix = '',
  });

  final int value;
  final TextStyle? style;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Text('$value$suffix', style: style);
    }
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 0, end: value),
      duration: AppAnimationDuration.progress,
      curve: AppAnimationCurve.entrance,
      builder: (context, animatedValue, child) =>
          Text('$animatedValue$suffix', style: style),
    );
  }
}
