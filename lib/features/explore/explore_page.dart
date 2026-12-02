import 'package:flutter/material.dart';
import 'package:gymtactx/features/explore/model/fitness_article.dart';
import 'package:gymtactx/features/explore/model/workout_template.dart';
import 'package:gymtactx/features/explore/view/calculators_page.dart';
import 'package:gymtactx/features/explore/view/exercise_library_page.dart';
import 'package:gymtactx/features/explore/view/favorites_page.dart';
import 'package:gymtactx/features/explore/view/fitness_article_detail_page.dart';
import 'package:gymtactx/features/explore/view/fitness_guide_page.dart';
import 'package:gymtactx/features/explore/view/workout_template_detail_page.dart';
import 'package:gymtactx/features/explore/view/workout_templates_page.dart';
import 'package:gymtactx/features/explore/widget/fitness_guide_card.dart';
import 'package:gymtactx/features/explore/widget/popular_programs_card.dart';

import '../../product/language/app_strings.dart';
import 'data/explore_mock_data.dart';
import 'widget/explore_categories.dart';
import 'widget/gym_announcements_card.dart';
import '../program/model/exercise.dart';
import 'widget/muscle_groups_card.dart';

class ExplorePage extends StatefulWidget {
  const ExplorePage({super.key, this.gymId = ExploreMockData.demoGymId});

  final String? gymId;

  @override
  State<ExplorePage> createState() => _ExplorePageState();
}

class _ExplorePageState extends State<ExplorePage>
    with AutomaticKeepAliveClientMixin {
  final ExploreMockData _mockData = const ExploreMockData();
  final AppStrings _strings = const AppStrings();

  final TextEditingController _searchController = TextEditingController();

  final double _pagePadding = 16;
  final double _sectionSpacing = 24;

  String _searchQuery = '';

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
          padding: EdgeInsets.all(_pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              const SizedBox(height: 20),
              _buildSearchField(),
              SizedBox(height: _sectionSpacing),
              _buildGymNewsSection(),
              SizedBox(height: _sectionSpacing),
              ExploreCategories(
                onExercisesTap: _openExerciseLibrary,
                onProgramsTap: _openPrograms,
                onFitnessGuideTap: _openFitnessGuide,
                onCalculatorsTap: _openCalculators,
              ),
              SizedBox(height: _sectionSpacing),
              MuscleGroupsCard(
                onMuscleGroupSelected: _openMuscleExercises,
                onSeeAllTap: _openExerciseLibrary,
              ),
              SizedBox(height: _sectionSpacing),
              PopularProgramsCard(
                programs: _mockData.getPopularPrograms(),
                onProgramSelected: _openProgramDetail,
                onSeeAllTap: _openPrograms,
              ),
              SizedBox(height: _sectionSpacing),
              FitnessGuideCard(
                articles: _mockData.getFitnessArticles(),
                onArticleSelected: _openArticleDetail,
                onSeeAllTap: _openFitnessGuide,
              ),
            ],
          ),
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    final theme = Theme.of(context);

    return AppBar(
      leading: Icon(Icons.bolt_rounded, color: theme.colorScheme.primary),
      title: Text(_strings.explore),
      centerTitle: true,
      actions: [
        IconButton(
          onPressed: _openFavorites,
          tooltip: _strings.favorites,
          icon: Icon(
            Icons.bookmark_border_rounded,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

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

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onChanged: _onSearchChanged,
      decoration: InputDecoration(
        hintText: _strings.exploreSearchHint,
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

  Widget _buildGymNewsSection() {
    return GymAnnouncementsCard(
      announcements: _mockData.getGymAnnouncements(widget.gymId),
      gymName: ExploreMockData.demoGymName,
      hasGymMembership: widget.gymId != null,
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

  void _openFavorites() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (context) => const FavoritesPage()),
    );
  }

  void _openExerciseLibrary() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const ExerciseLibraryPage(),
      ),
    );
  }

  void _openMuscleExercises(MuscleGroup muscleGroup) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            ExerciseLibraryPage(initialMuscleGroup: muscleGroup),
      ),
    );
  }

  void _openPrograms() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const WorkoutTemplatesPage(),
      ),
    );
  }

  void _openProgramDetail(WorkoutTemplate program) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => WorkoutTemplateDetailPage(program: program),
      ),
    );
  }

  void _openFitnessGuide() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (context) => const FitnessGuidePage()),
    );
  }

  void _openArticleDetail(FitnessArticle article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => FitnessArticleDetailPage(article: article),
      ),
    );
  }

  void _openCalculators() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (context) => const CalculatorsPage()),
    );
  }
}
