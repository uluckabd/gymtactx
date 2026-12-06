import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_curve.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/app_page_transition.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../data/explore_mock_data.dart';
import '../model/fitness_article.dart';
import '../widget/fitness_article_card.dart';
import 'fitness_article_detail_page.dart';

class FitnessGuidePage extends StatefulWidget {
  const FitnessGuidePage({super.key});

  @override
  State<FitnessGuidePage> createState() => _FitnessGuidePageState();
}

class _FitnessGuidePageState extends State<FitnessGuidePage> {
  final AppStrings _strings = const AppStrings();
  final ExploreMockData _mockData = const ExploreMockData();

  final TextEditingController _searchController = TextEditingController();

  static const _searchDelay = Duration(milliseconds: 300);
  Timer? _searchTimer;
  String _searchQuery = '';
  late List<FitnessArticle> _filteredArticles;
  late Map<Key, int> _articleIndices;

  FitnessArticleCategory? _selectedCategory;

  @override
  void initState() {
    super.initState();
    _refreshArticles();
  }

  void _refreshArticles() {
    _filteredArticles = List<FitnessArticle>.unmodifiable(
      _mockData.filterArticles(
        query: _searchQuery,
        category: _selectedCategory,
      ),
    );
    _articleIndices = {
      for (int index = 0; index < _filteredArticles.length; index++)
        ValueKey(_filteredArticles[index].id): index,
    };
  }

  @override
  void dispose() {
    _cancelSearchTimer();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<FitnessArticle> articles = _filteredArticles;

    return Scaffold(
      appBar: AppBar(title: Text(_strings.fitnessGuide), centerTitle: true),
      body: SafeArea(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeSlideAnimation(child: _buildHeader()),
                    const SizedBox(height: 20),
                    FadeSlideAnimation(
                      delay: AppAnimationDuration.staggerInterval,
                      child: _buildSearchField(),
                    ),
                    const SizedBox(height: 16),
                    FadeSlideAnimation(
                      delay: AppAnimationDuration.staggerInterval * 2,
                      child: _buildCategoryFilters(),
                    ),
                    const SizedBox(height: 24),
                    FadeSlideAnimation(
                      delay: AppAnimationDuration.staggerInterval * 3,
                      child: _buildResultsHeader(articles.length),
                    ),
                  ],
                ),
              ),
            ),
            if (articles.isEmpty)
              SliverToBoxAdapter(
                child: FadeSlideAnimation(child: _buildEmptyState()),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                sliver: _buildArticleList(articles),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.fitnessGuideTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _strings.fitnessGuideSubtitle,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onChanged: _onSearchChanged,
      onSubmitted: (value) {
        _applySearch(value);
        FocusScope.of(context).unfocus();
      },
      decoration: InputDecoration(
        hintText: _strings.articleSearchHint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: ValueListenableBuilder<TextEditingValue>(
          valueListenable: _searchController,
          builder: (context, value, child) {
            return AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppAnimationDuration.fast,
              child: value.text.isNotEmpty
                  ? ScaleTapAnimation(
                      key: const ValueKey('clear_search'),
                      pressedScale: 0.90,
                      child: IconButton(
                        onPressed: _clearSearch,
                        icon: const Icon(Icons.close_rounded),
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey('empty_search')),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCategoryFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildCategoryChip(title: _strings.filterAll, category: null),
        ...FitnessArticleCategory.values.map(
          (category) =>
              _buildCategoryChip(title: category.title, category: category),
        ),
      ],
    );
  }

  Widget _buildCategoryChip({
    required String title,
    required FitnessArticleCategory? category,
  }) {
    final theme = Theme.of(context);

    final bool isSelected = _selectedCategory == category;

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
          if (_selectedCategory == category) return;

          _cancelSearchTimer();

          setState(() {
            _selectedCategory = category;
            _searchQuery = _searchController.text.trim();
            _refreshArticles();
          });
        },
      ),
    );
  }

  Widget _buildResultsHeader(int count) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.articles,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.counter,
          child: Text(
            _strings.matchingArticles(count),
            key: ValueKey(count),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildArticleList(List<FitnessArticle> articles) {
    final articleIndices = _articleIndices;

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final FitnessArticle article = articles[index];

          return FadeSlideAnimation(
            key: ValueKey(article.id),
            delay:
                AppAnimationDuration.staggerInterval * (index > 3 ? 3 : index),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ScaleTapAnimation(
                pressedScale: 0.97,
                child: FitnessArticleCard(
                  article: article,
                  shouldShowSummary: true,
                  onTap: () => _openArticle(article),
                ),
              ),
            ),
          );
        },
        childCount: articles.length,
        findChildIndexCallback: (key) => articleIndices[key],
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);

    final bool areAnimationsDisabled = MediaQuery.disableAnimationsOf(context);

    return Padding(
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
              size: 50,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            _strings.noArticlesFound,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          ScaleTapAnimation(
            pressedScale: 0.94,
            child: TextButton(
              onPressed: _clearFilters,
              child: Text(_strings.clearFilters),
            ),
          ),
        ],
      ),
    );
  }

  void _cancelSearchTimer() {
    _searchTimer?.cancel();
    _searchTimer = null;
  }

  void _onSearchChanged(String value) {
    _cancelSearchTimer();

    final query = value.trim();

    if (query == _searchQuery) return;

    if (query.isEmpty) {
      _applySearch(query);
      return;
    }

    _searchTimer = Timer(_searchDelay, () {
      _searchTimer = null;

      if (!mounted) return;

      _applySearch(query);
    });
  }

  void _applySearch(String value) {
    _cancelSearchTimer();

    final query = value.trim();

    if (!mounted || query == _searchQuery) return;

    setState(() {
      _searchQuery = query;
      _refreshArticles();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _applySearch('');
  }

  void _clearFilters() {
    _cancelSearchTimer();
    _searchController.clear();

    if (_searchQuery.isEmpty && _selectedCategory == null) return;

    setState(() {
      _searchQuery = '';
      _selectedCategory = null;
      _refreshArticles();
    });
  }

  void _openArticle(FitnessArticle article) {
    FocusScope.of(context).unfocus();

    Navigator.of(context).push<void>(
      AppPageTransition<void>(page: FitnessArticleDetailPage(article: article)),
    );
  }
}
