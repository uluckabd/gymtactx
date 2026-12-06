import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gymtactx/features/explore/view/favorites_page.dart';
import 'package:gymtactx/features/explore/view/fitness_guide_page.dart';
import 'package:gymtactx/features/explore/widget/explore_search_results.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/app_page_transition.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import '../data/explore_mock_data.dart';
import '../model/exercise_detail.dart';
import '../model/explore_search_result.dart';
import '../model/fitness_article.dart';
import '../model/workout_template.dart';
import '../service/explore_search_service.dart';
import 'calculators_page.dart';
import 'exercise_detail_page.dart';
import 'exercise_library_page.dart';
import 'fitness_article_detail_page.dart';
import 'workout_template_detail_page.dart';
import 'workout_templates_page.dart';
import '../widget/explore_categories.dart';
import '../widget/fitness_guide_card.dart';
import '../widget/gym_announcements_card.dart';
import '../widget/muscle_groups_card.dart';
import '../widget/popular_programs_card.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, this.gymId = ExploreMockData.demoGymId});

  final String? gymId;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage> {
  final AppStrings _strings = const AppStrings();

  final ExploreMockData _mockData = const ExploreMockData();

  final ExploreSearchService _searchService = const ExploreSearchService();

  final TextEditingController _searchController = TextEditingController();

  final double _pagePadding = 16;
  final double _sectionSpacing = 24;

  static const _searchDebounceDuration = Duration(milliseconds: 300);

  Timer? _searchDebounce;
  String _searchQuery = '';

  // null: normal Keşfet içeriği; isSearchPending: arama bekleniyor.
  final ValueNotifier<
    ({bool isSearchPending, List<ExploreSearchResult> results})?
  >
  _searchState =
      ValueNotifier<
        ({bool isSearchPending, List<ExploreSearchResult> results})?
      >(null);

  late final _popularPrograms = _mockData.getPopularPrograms();
  late final _fitnessArticles = _mockData.getFitnessArticles();

  @override
  void dispose() {
    _cancelSearchDebounce();
    _searchState.dispose();
    _searchController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: SafeArea(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                _pagePadding,
                _pagePadding,
                _pagePadding,
                _sectionSpacing,
              ),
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
                  ],
                ),
              ),
            ),
            _ExploreSearchSliver(
              searchState: _searchState,
              horizontalPadding: _pagePadding,
              browseContent: _buildExploreContent(),
              onResultSelected: _openSearchResult,
            ),
            SliverToBoxAdapter(child: SizedBox(height: _pagePadding + 50)),
          ],
        ),
      ),
    );
  }

  // AppBar

  AppBar _buildAppBar() {
    final theme = Theme.of(context);

    return AppBar(
      leading: Icon(Icons.bolt_rounded, color: theme.colorScheme.primary),
      title: Text(_strings.explore),
      centerTitle: true,
      actions: [
        ScaleTapAnimation(
          pressedScale: 0.90,
          child: IconButton(
            onPressed: _openFavorites,
            tooltip: _strings.favorites,
            icon: Icon(
              Icons.bookmark_border_rounded,
              color: theme.colorScheme.primary,
            ),
          ),
        ),
      ],
    );
  }

  // Başlık

  Widget _buildHeader() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.exploreTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _strings.exploreDescription,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  // Arama çubuğu

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onChanged: _onSearchChanged,
      onSubmitted: (value) {
        _submitSearch(value);
        FocusScope.of(context).unfocus();
      },
      decoration: InputDecoration(
        hintText: _strings.exploreSearchHint,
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

  // Normal Keşfet ekranı

  Widget _buildExploreContent() {
    return SliverList(
      key: const ValueKey('explore_content'),
      delegate: SliverChildBuilderDelegate((context, index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index == 4 ? 0 : _sectionSpacing),
          child: FadeSlideAnimation(
            delay: AppAnimationDuration.staggerInterval * (index == 0 ? 2 : 3),
            child: _buildExploreSection(index),
          ),
        );
      }, childCount: 5),
    );
  }

  Widget _buildExploreSection(int index) {
    switch (index) {
      case 0:
        return _buildGymAnnouncementsSection();
      case 1:
        return ExploreCategories(
          onExercisesTap: _openExerciseLibrary,
          onProgramsTap: _openPrograms,
          onFitnessGuideTap: _openFitnessGuide,
          onCalculatorsTap: _openCalculators,
        );
      case 2:
        return MuscleGroupsCard(
          onMuscleGroupSelected: _openMuscleExercises,
          onSeeAllTap: _openExerciseLibrary,
        );
      case 3:
        return PopularProgramsCard(
          programs: _popularPrograms,
          onProgramSelected: _openProgramDetail,
          onSeeAllTap: _openPrograms,
        );
      case 4:
        return FitnessGuideCard(
          articles: _fitnessArticles,
          onArticleSelected: _openArticleDetail,
          onSeeAllTap: _openFitnessGuide,
        );
      default:
        return const SizedBox.shrink();
    }
  }

  // Salon duyurular?

  Widget _buildGymAnnouncementsSection() {
    return GymAnnouncementsCard(
      announcements: _mockData.getGymAnnouncements(widget.gymId),
      gymName: ExploreMockData.demoGymName,
      hasGymMembership: widget.gymId != null,
    );
  }

  // Arama işlemleri
  void _cancelSearchDebounce() {
    _searchDebounce?.cancel();
    _searchDebounce = null;
  }

  void _onSearchChanged(String value) {
    final query = value.trim();
    if (query == _searchQuery) return;

    _searchDebounce?.cancel();
    _searchQuery = query;

    if (query.isEmpty) {
      _searchState.value = null;
      return;
    }

    if (_searchState.value?.isSearchPending != true) {
      _searchState.value = (
        isSearchPending: true,
        results: _searchState.value?.results ?? const <ExploreSearchResult>[],
      );
    }

    _searchDebounce = Timer(_searchDebounceDuration, () {
      _searchDebounce = null;
      _performSearch(query);
    });
  }

  void _performSearch(String query) {
    if (!mounted || query != _searchQuery || query.isEmpty) return;

    _searchState.value = (
      isSearchPending: false,
      results: _searchService.search(query),
    );
  }

  void _submitSearch(String value) {
    _onSearchChanged(value);
    _cancelSearchDebounce();
    if (_searchState.value?.isSearchPending == true) {
      _performSearch(_searchQuery);
    }
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');

    FocusScope.of(context).unfocus();
  }

  void _openSearchResult(ExploreSearchResult result) {
    FocusScope.of(context).unfocus();

    switch (result.type) {
      case ExploreSearchType.exercise:
        _openExerciseDetail(result.exercise!);
        break;

      case ExploreSearchType.program:
        _openProgramDetail(result.program!);
        break;

      case ExploreSearchType.article:
        _openArticleDetail(result.article!);
        break;
    }
  }

  // Favoriler

  void _openFavorites() {
    _openPage(const FavoritesPage());
  }

  // Hareket kütüphanesi

  void _openExerciseLibrary() {
    _openPage(const ExerciseLibraryPage());
  }

  void _openMuscleExercises(MuscleGroup muscleGroup) {
    _openPage(ExerciseLibraryPage(initialMuscleGroup: muscleGroup));
  }

  void _openExerciseDetail(ExerciseDetail detail) {
    _openPage(ExerciseDetailPage(detail: detail));
  }

  // Hazır programlar

  void _openPrograms() {
    _openPage(const WorkoutTemplatesPage());
  }

  void _openProgramDetail(WorkoutTemplate program) {
    _openPage(WorkoutTemplateDetailPage(program: program));
  }

  // Fitness rehberi

  void _openFitnessGuide() {
    _openPage(const FitnessGuidePage());
  }

  void _openArticleDetail(FitnessArticle article) {
    _openPage(FitnessArticleDetailPage(article: article));
  }

  // Hesaplayıcılar

  void _openCalculators() {
    _openPage(const CalculatorsPage());
  }

  void _openPage(Widget page) {
    FocusScope.of(context).unfocus();

    Navigator.of(context).push<void>(AppPageTransition<void>(page: page));
  }
}

class _ExploreSearchSliver extends StatelessWidget {
  const _ExploreSearchSliver({
    required this.searchState,
    required this.horizontalPadding,
    required this.browseContent,
    required this.onResultSelected,
  });

  final ValueNotifier<
    ({bool isSearchPending, List<ExploreSearchResult> results})?
  >
  searchState;
  final double horizontalPadding;
  final Widget browseContent;
  final ValueChanged<ExploreSearchResult> onResultSelected;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: searchState,
      child: browseContent,
      builder: (context, state, child) {
        return SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
          sliver: state == null
              ? child!
              : SliverMainAxisGroup(
                  slivers: [
                    SliverToBoxAdapter(
                      child: state.isSearchPending
                          ? const Padding(
                              padding: EdgeInsets.all(24),
                              child: Center(child: CircularProgressIndicator()),
                            )
                          : const SizedBox.shrink(),
                    ),
                    SliverOffstage(
                      offstage: state.isSearchPending,
                      sliver: TickerMode(
                        enabled: !state.isSearchPending,
                        child: ExploreSearchResults(
                          key: const ValueKey('search_results'),
                          results: state.results,
                          onResultSelected: onResultSelected,
                        ),
                      ),
                    ),
                  ],
                ),
        );
      },
    );
  }
}
