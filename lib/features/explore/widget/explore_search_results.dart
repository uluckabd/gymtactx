import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import '../model/exercise_detail.dart';
import '../model/explore_search_result.dart';
import '../model/fitness_article.dart';
import '../model/workout_template.dart';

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

  List<ExploreSearchResult> get _filteredResults {
    if (_selectedType == null) {
      return widget.results;
    }

    return widget.results
        .where((result) => result.type == _selectedType)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<ExploreSearchResult> results = _filteredResults;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFilters(),
        const SizedBox(height: 20),
        _buildResultsHeader(results.length),
        const SizedBox(height: 16),
        if (results.isEmpty)
          _buildEmptyState()
        else
          ...ExploreSearchType.values.map(
            (type) => _buildResultGroup(type, results),
          ),
      ],
    );
  }

  // Kategori filtreleri

  Widget _buildFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildFilterChip(title: _strings.allTime, type: null),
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

    return ChoiceChip(
      label: Text(title),
      selected: isSelected,
      showCheckmark: false,
      selectedColor: theme.colorScheme.primary,
      backgroundColor: theme.colorScheme.surface,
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
        setState(() {
          _selectedType = type;
        });
      },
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
        Text(
          '$count ${_strings.resultsFound}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // Sonuçları kategoriye göre gruplama

  Widget _buildResultGroup(
    ExploreSearchType type,
    List<ExploreSearchResult> results,
  ) {
    final theme = Theme.of(context);

    final List<ExploreSearchResult> groupedResults = results
        .where((result) => result.type == type)
        .toList();

    if (groupedResults.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              Text(
                '${groupedResults.length}',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...groupedResults.map(
            (result) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _SearchResultCard(
                result: result,
                onTap: () => widget.onResultSelected(result),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Sonuç bulunamadığında

  Widget _buildEmptyState() {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 60,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              _strings.noResultsFound,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _strings.searchAgain,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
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

        return '${article.category.title} · '
            '${article.readingTimeMinutes} '
            '${_strings.minuteRead}';
    }
  }
}
