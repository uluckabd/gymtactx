import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import '../controller/explore_favorites_controller.dart';
import '../model/exercise_detail.dart';
import '../model/fitness_article.dart';
import '../model/workout_template.dart';
import '../widget/explore_favorite_button.dart';
import 'exercise_detail_page.dart';
import 'fitness_article_detail_page.dart';
import 'workout_template_detail_page.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage>
    with SingleTickerProviderStateMixin {
  final AppStrings _strings = const AppStrings();

  final ExploreFavoritesController _controller =
      ExploreFavoritesController.instance;

  late final TabController _tabController;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_strings.favorites), centerTitle: true),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _controller,
          builder: (context, child) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 20),
                      _buildSummaryCard(),
                      const SizedBox(height: 20),
                      _buildTabBar(),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildExerciseFavorites(),
                      _buildProgramFavorites(),
                      _buildArticleFavorites(),
                    ],
                  ),
                ),
              ],
            );
          },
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
          _strings.favoritesTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _strings.favoritesDescription,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Row(
        children: [
          Expanded(
            child: _FavoriteSummaryItem(
              icon: Icons.fitness_center_rounded,
              title: _strings.savedExercises,
              count: _controller.exerciseCount,
              onTap: () => _tabController.animateTo(0),
            ),
          ),
          _buildSummaryDivider(),
          Expanded(
            child: _FavoriteSummaryItem(
              icon: Icons.assignment_outlined,
              title: _strings.savedPrograms,
              count: _controller.programCount,
              onTap: () => _tabController.animateTo(1),
            ),
          ),
          _buildSummaryDivider(),
          Expanded(
            child: _FavoriteSummaryItem(
              icon: Icons.menu_book_rounded,
              title: _strings.savedArticles,
              count: _controller.articleCount,
              onTap: () => _tabController.animateTo(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryDivider() {
    return SizedBox(
      height: 60,
      child: VerticalDivider(color: Theme.of(context).colorScheme.outline),
    );
  }

  Widget _buildTabBar() {
    final theme = Theme.of(context);

    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: TabBar(
        controller: _tabController,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        indicator: BoxDecoration(
          color: theme.colorScheme.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        labelColor: theme.colorScheme.onPrimary,
        unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
        labelPadding: const EdgeInsets.symmetric(horizontal: 4),
        labelStyle: theme.textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
        tabs: [
          Tab(text: _strings.savedExercises),
          Tab(text: _strings.savedPrograms),
          Tab(text: _strings.savedArticles),
        ],
      ),
    );
  }

  // Favori hareketler

  Widget _buildExerciseFavorites() {
    final List<ExerciseDetail> exercises = _controller.favoriteExercises;

    if (exercises.isEmpty) {
      return _buildEmptyState(_strings.noFavoriteExercises);
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: exercises.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final ExerciseDetail detail = exercises[index];

        final String subtitle = [
          if (detail.exercise.muscleGroup != null)
            detail.exercise.muscleGroup!.title,
          detail.equipment.title,
        ].join(' · ');

        return _FavoriteListItem(
          icon: Icons.fitness_center_rounded,
          title: detail.exercise.name,
          subtitle: subtitle,
          onTap: () => _openExercise(detail),
          isFavorite: () => _controller.isExerciseFavorite(detail.id),
          onFavoriteTap: () => _controller.toggleExercise(detail.id),
        );
      },
    );
  }

  // Favori programlar

  Widget _buildProgramFavorites() {
    final List<WorkoutTemplate> programs = _controller.favoritePrograms;

    if (programs.isEmpty) {
      return _buildEmptyState(_strings.noFavoritePrograms);
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: programs.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final WorkoutTemplate program = programs[index];

        return _FavoriteListItem(
          icon: Icons.assignment_outlined,
          title: program.title,
          subtitle:
              '${program.difficulty.title} · '
              '${program.daysPerWeek} ${_strings.daysPerWeek}',
          onTap: () => _openProgram(program),
          isFavorite: () => _controller.isProgramFavorite(program.id),
          onFavoriteTap: () => _controller.toggleProgram(program.id),
        );
      },
    );
  }

  // Favori makaleler

  Widget _buildArticleFavorites() {
    final List<FitnessArticle> articles = _controller.favoriteArticles;

    if (articles.isEmpty) {
      return _buildEmptyState(_strings.noFavoriteArticles);
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      itemCount: articles.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final FitnessArticle article = articles[index];

        return _FavoriteListItem(
          icon: Icons.menu_book_rounded,
          title: article.title,
          subtitle:
              '${article.category.title} · '
              '${article.readingTimeMinutes} '
              '${_strings.minuteRead}',
          onTap: () => _openArticle(article),
          isFavorite: () => _controller.isArticleFavorite(article.id),
          onFavoriteTap: () => _controller.toggleArticle(article.id),
        );
      },
    );
  }

  Widget _buildEmptyState(String message) {
    final theme = Theme.of(context);

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.bookmark_border_rounded,
              color: theme.colorScheme.primary,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Sayfa yönlendirmeleri

  void _openExercise(ExerciseDetail detail) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ExerciseDetailPage(detail: detail),
      ),
    );
  }

  void _openProgram(WorkoutTemplate program) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => WorkoutTemplateDetailPage(program: program),
      ),
    );
  }

  void _openArticle(FitnessArticle article) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => FitnessArticleDetailPage(article: article),
      ),
    );
  }
}

// Favori sayısı gösteren özet kartı

class _FavoriteSummaryItem extends StatelessWidget {
  const _FavoriteSummaryItem({
    required this.icon,
    required this.title,
    required this.count,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 26),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Ortak favori kartı

class _FavoriteListItem extends StatelessWidget {
  const _FavoriteListItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.isFavorite,
    required this.onFavoriteTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  final VoidCallback onTap;
  final bool Function() isFavorite;
  final VoidCallback onFavoriteTap;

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
              ExploreFavoriteButton(
                isFavorite: isFavorite,
                onTap: onFavoriteTap,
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
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: theme.colorScheme.primary, size: 26),
    );
  }

  Widget _buildInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
