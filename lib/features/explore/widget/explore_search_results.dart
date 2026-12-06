import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import '../model/exercise_detail.dart';
import '../model/explore_search_result.dart';
import '../model/fitness_article.dart';

class ExploreSearchResults extends StatefulWidget {
  const ExploreSearchResults({
    super.key,
    required this.results,
    required this.onResultSelected,
  });

  final List<ExploreSearchResult> results;

  final ValueChanged<ExploreSearchResult> onResultSelected;

  @override
  State<ExploreSearchResults> createState() => _ExploreSearchResultsState();
}

class _ExploreSearchResultsState extends State<ExploreSearchResults> {
  final AppStrings _strings = const AppStrings();

  ExploreSearchType? _selectedType;

  final _groups = <ExploreSearchType, List<ExploreSearchResult>>{};
  final _groupIndices = <ExploreSearchType, Map<Key, int>>{};
  int _totalCount = 0;

  @override
  void initState() {
    super.initState();
    _prepareResults();
  }

  @override
  void didUpdateWidget(covariant ExploreSearchResults oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.results, widget.results)) {
      _prepareResults();
    }
  }

  void _prepareResults() {
    _groups.clear();
    _groupIndices.clear();
    _totalCount = widget.results.length;

    for (final result in widget.results) {
      final group = _groups.putIfAbsent(result.type, () => []);
      final indices = _groupIndices.putIfAbsent(result.type, () => {});
      indices[_resultKey(result)] = group.length;
      group.add(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedType = _selectedType;
    final count = selectedType == null
        ? _totalCount
        : (_groups[selectedType]?.length ?? 0);

    // Bu bileşen bir sliver'dır; CustomScrollView.slivers içinde kullanılır.
    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeSlideAnimation(child: _buildFilters()),
              const SizedBox(height: 20),
              FadeSlideAnimation(
                delay: AppAnimationDuration.staggerInterval,
                child: _buildResultsHeader(count),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
        if (count == 0)
          SliverToBoxAdapter(
            key: const ValueKey('empty_results'),
            child: _buildEmptyState(),
          )
        else
          for (final type in ExploreSearchType.values)
            if ((selectedType == null || selectedType == type) &&
                _groups.containsKey(type))
              _buildResultGroup(type, _groups[type]!),
      ],
    );
  }

  // Kategori filtreleri

  Widget _buildFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildFilterChip(title: _strings.filterAll, type: null),
        ...ExploreSearchType.values.map(
          (type) => _buildFilterChip(title: type.title, type: type),
        ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String title,
    required ExploreSearchType? type,
  }) {
    final theme = Theme.of(context);

    final bool isSelected = _selectedType == type;

    return ScaleTapAnimation(
      pressedScale: 0.94,
      child: ChoiceChip(
        label: Text(title),
        selected: isSelected,
        showCheckmark: false,
        selectedColor: theme.colorScheme.primary,
        backgroundColor: theme.colorScheme.surface,
        chipAnimationStyle: ChipAnimationStyle(
          selectAnimation: AnimationStyle(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppAnimationDuration.navigation,
            curve: AppAnimationCurve.smooth,
          ),
        ),
        labelStyle: theme.textTheme.labelMedium?.copyWith(
          color: isSelected
              ? theme.colorScheme.onPrimary
              : theme.colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide(
          color: isSelected
              ? theme.colorScheme.primary
              : theme.colorScheme.outline,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        onSelected: (_) {
          if (_selectedType == type) return;

          setState(() {
            _selectedType = type;
          });
        },
      ),
    );
  }

  // Sonuç sayısı

  Widget _buildResultsHeader(int count) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.searchResults,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.counter,
          transitionBuilder: _buildCountTransition,
          child: Text(
            _strings.matchingResults(count),
            key: ValueKey(count),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  static Widget _buildCountTransition(
    Widget child,
    Animation<double> animation,
  ) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.3),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }

  // Sonuçları kategoriye göre gruplama

  Widget _buildResultGroup(
    ExploreSearchType type,
    List<ExploreSearchResult> results,
  ) {
    final indices = _groupIndices[type]!;

    return SliverMainAxisGroup(
      key: ValueKey(type),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FadeSlideAnimation(
              child: _buildGroupHeader(type, results.length),
            ),
          ),
        ),
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final result = results[index];

              return FadeSlideAnimation(
                key: _resultKey(result),
                delay:
                    AppAnimationDuration.staggerInterval *
                    (index > 3 ? 3 : index),
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: ScaleTapAnimation(
                    pressedScale: 0.97,
                    child: _SearchResultCard(
                      result: result,
                      onTap: () => widget.onResultSelected(result),
                    ),
                  ),
                ),
              );
            },
            childCount: results.length,
            findChildIndexCallback: (key) => indices[key],
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
    );
  }

  Key _resultKey(ExploreSearchResult result) {
    final id = switch (result.type) {
      ExploreSearchType.exercise => result.exercise!.id,
      ExploreSearchType.program => result.program!.id,
      ExploreSearchType.article => result.article!.id,
    };
    return ValueKey((result.type, id));
  }

  Widget _buildGroupHeader(ExploreSearchType type, int count) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            type.title,
            style: theme.textTheme.titleMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.counter,
          child: Text(
            '$count',
            key: ValueKey(count),
            style: theme.textTheme.bodySmall,
          ),
        ),
      ],
    );
  }

  // Sonuç bulunamadığında

  Widget _buildEmptyState() {
    final theme = Theme.of(context);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween<double>(
                begin: areAnimationsDisabled ? 1.0 : 0.65,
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
                Icons.search_off_rounded,
                size: 60,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval,
              child: Text(
                _strings.noResultsFound,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            FadeSlideAnimation(
              delay: AppAnimationDuration.staggerInterval * 2,
              child: Text(
                _strings.searchAgain,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Arama sonucu kartı

class _SearchResultCard extends StatelessWidget {
  const _SearchResultCard({required this.result, required this.onTap});

  final ExploreSearchResult result;
  final VoidCallback onTap;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderRadius = BorderRadius.circular(14);

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: borderRadius,
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Row(
            children: [
              _buildIcon(context),
              const SizedBox(width: 12),
              Expanded(child: _buildInformation(context)),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(_resultIcon, size: 28, color: theme.colorScheme.primary),
    );
  }

  Widget _buildInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          result.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  IconData get _resultIcon {
    switch (result.type) {
      case ExploreSearchType.exercise:
        return Icons.fitness_center_rounded;

      case ExploreSearchType.program:
        return Icons.assignment_outlined;

      case ExploreSearchType.article:
        return Icons.menu_book_rounded;
    }
  }

  String get _subtitle {
    switch (result.type) {
      case ExploreSearchType.exercise:
        final detail = result.exercise!;

        return [
          if (detail.exercise.muscleGroup != null)
            detail.exercise.muscleGroup!.title,
          detail.equipment.title,
        ].join(' · ');

      case ExploreSearchType.program:
        final program = result.program!;

        return '${program.difficulty.title} · '
            '${program.daysPerWeek} '
            '${_strings.daysPerWeek}';

      case ExploreSearchType.article:
        final article = result.article!;

        return _strings.articleMetadata(
          article.category.title,
          article.readingTimeMinutes,
        );
    }
  }
}
