import 'package:flutter/material.dart';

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

  String _searchQuery = '';

  FitnessArticleCategory? _selectedCategory;

  List<FitnessArticle> get _filteredArticles {
    return _mockData.filterArticles(
      query: _searchQuery,
      category: _selectedCategory,
    );
  }

  @override
  void dispose() {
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
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 20),
                    _buildSearchField(),
                    const SizedBox(height: 16),
                    _buildCategoryFilters(),
                    const SizedBox(height: 24),
                    _buildResultsHeader(articles.length),
                  ],
                ),
              ),
            ),
            if (articles.isEmpty)
              SliverToBoxAdapter(child: _buildEmptyState())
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
      decoration: InputDecoration(
        hintText: _strings.articleSearchHint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: _clearSearch,
                icon: const Icon(Icons.close_rounded),
              )
            : null,
      ),
    );
  }

  Widget _buildCategoryFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildCategoryChip(title: _strings.allTime, category: null),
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
          _selectedCategory = category;
        });
      },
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
        Text(
          '$count ${_strings.articlesFound}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildArticleList(List<FitnessArticle> articles) {
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final FitnessArticle article = articles[index];

        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: FitnessArticleCard(
            article: article,
            showSummary: true,
            onTap: () => _openArticle(article),
          ),
        );
      }, childCount: articles.length),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 50,
            color: theme.colorScheme.primary,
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
          TextButton(
            onPressed: _clearFilters,
            child: Text(_strings.clearFilters),
          ),
        ],
      ),
    );
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
  }

  void _clearFilters() {
    _searchController.clear();

    setState(() {
      _searchQuery = '';
      _selectedCategory = null;
    });
  }

  void _openArticle(FitnessArticle article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => FitnessArticleDetailPage(article: article),
      ),
    );
  }
}
