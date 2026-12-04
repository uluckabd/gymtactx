import '../../product/animation/app_animation_curve.dart';

import 'package:flutter/material.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';
import 'package:gymtactx/product/animation/app_page_transition.dart';
import 'package:gymtactx/product/animation/fade_slide_animation.dart';
import 'package:gymtactx/product/animation/scale_tap_animation.dart';

import '../../product/language/app_strings.dart';
import '../program/model/exercise.dart';
import 'data/explore_mock_data.dart';
import 'model/exercise_detail.dart';
import 'model/explore_search_result.dart';
import 'model/fitness_article.dart';
import 'model/workout_template.dart';
import 'service/explore_search_service.dart';
import 'view/calculators_page.dart';
import 'view/exercise_detail_page.dart';
import 'view/exercise_library_page.dart';
import 'view/favorites_page.dart';
import 'view/fitness_article_detail_page.dart';
import 'view/fitness_guide_page.dart';
import 'view/workout_template_detail_page.dart';
import 'view/workout_templates_page.dart';
import 'widget/explore_categories.dart';
import 'widget/explore_search_results.dart';
import 'widget/fitness_guide_card.dart';
import 'widget/gym_announcements_card.dart';
import 'widget/muscle_groups_card.dart';
import 'widget/popular_programs_card.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, this.gymId = ExploreMockData.demoGymId});

  final String? gymId;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage>
    with AutomaticKeepAliveClientMixin {
  final AppStrings _strings = const AppStrings();

  final ExploreMockData _mockData = const ExploreMockData();

  final ExploreSearchService _searchService = const ExploreSearchService();

  final TextEditingController _searchController = TextEditingController();

  final double _pagePadding = 16;
  final double _sectionSpacing = 24;

  String _searchQuery = '';

  List<ExploreSearchResult> _searchResults = [];

  bool get _isSearching => _searchQuery.trim().isNotEmpty;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      appBar: _buildAppBar(),
      body: SafeArea(
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            _pagePadding,
            _pagePadding,
            _pagePadding,
            _pagePadding + 50,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeSlideAnimation(child: _buildHeader()),

              const SizedBox(height: 20),

              FadeSlideAnimation(
                delay: AppAnimationDuration.staggerInterval,
                child: _buildSearchField(),
              ),

              SizedBox(height: _sectionSpacing),

              _buildContentTransition(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContentTransition() {
    return AnimatedSwitcher(
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.normal,
      switchInCurve: AppAnimationCurve.entrance,
      switchOutCurve: AppAnimationCurve.exit,
      layoutBuilder: (currentChild, previousChildren) {
        return Stack(
          alignment: Alignment.topCenter,
          children: [
            ...previousChildren.map((child) => IgnorePointer(child: child)),
            if (currentChild != null) currentChild,
          ],
        );
      },
      child: _isSearching
          ? KeyedSubtree(
              key: const ValueKey('search_results'),
              child: ExploreSearchResults(
                results: _searchResults,
                onResultSelected: _openSearchResult,
              ),
            )
          : KeyedSubtree(
              key: const ValueKey('explore_content'),
              child: _buildExploreContent(),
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
      onSubmitted: (_) {
        FocusScope.of(context).unfocus();
      },
      decoration: InputDecoration(
        hintText: _strings.exploreSearchHint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.fast,
          child: _searchQuery.isNotEmpty
              ? ScaleTapAnimation(
                  key: const ValueKey('clear_search'),
                  pressedScale: 0.90,
                  child: IconButton(
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.close_rounded),
                  ),
                )
              : const SizedBox.shrink(key: ValueKey('empty_search')),
        ),
      ),
    );
  }

  // Normal Keşfet ekranı

  Widget _buildExploreContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FadeSlideAnimation(
          delay: AppAnimationDuration.staggerInterval * 2,
          child: _buildGymNewsSection(),
        ),

        SizedBox(height: _sectionSpacing),

        FadeSlideAnimation(
          delay: AppAnimationDuration.staggerInterval * 3,
          child: ExploreCategories(
            onExercisesTap: _openExerciseLibrary,
            onProgramsTap: _openPrograms,
            onFitnessGuideTap: _openFitnessGuide,
            onCalculatorsTap: _openCalculators,
          ),
        ),

        SizedBox(height: _sectionSpacing),

        FadeSlideAnimation(
          delay: AppAnimationDuration.staggerInterval * 4,
          child: MuscleGroupsCard(
            onMuscleGroupSelected: _openMuscleExercises,
            onSeeAllTap: _openExerciseLibrary,
          ),
        ),

        SizedBox(height: _sectionSpacing),

        FadeSlideAnimation(
          delay: AppAnimationDuration.staggerInterval * 5,
          child: PopularProgramsCard(
            programs: _mockData.getPopularPrograms(),
            onProgramSelected: _openProgramDetail,
            onSeeAllTap: _openPrograms,
          ),
        ),

        SizedBox(height: _sectionSpacing),

        FadeSlideAnimation(
          delay: AppAnimationDuration.staggerInterval * 6,
          child: FitnessGuideCard(
            articles: _mockData.getFitnessArticles(),
            onArticleSelected: _openArticleDetail,
            onSeeAllTap: _openFitnessGuide,
          ),
        ),
      ],
    );
  }

  // Salon haberleri

  Widget _buildGymNewsSection() {
    return GymAnnouncementsCard(
      announcements: _mockData.getGymAnnouncements(widget.gymId),
      gymName: ExploreMockData.demoGymName,
      hasGymMembership: widget.gymId != null,
    );
  }

  // Arama işlemleri

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value;
      _searchResults = _searchService.search(value);
    });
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
