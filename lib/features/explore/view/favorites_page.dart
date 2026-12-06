import 'package:flutter/material.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/app_page_transition.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/animation/scale_tap_animation.dart';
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
  late final ValueNotifier<_FavoriteCategory<ExerciseDetail>> _exercises;
  late final ValueNotifier<_FavoriteCategory<WorkoutTemplate>> _programs;
  late final ValueNotifier<_FavoriteCategory<FitnessArticle>> _articles;

  @override
  void initState() {
    super.initState();

    _tabController = TabController(
      length: 3,
      vsync: this,
      animationDuration: AppAnimationDuration.pageTransition,
    );
    _exercises = ValueNotifier(
      _FavoriteCategory(
        _controller.favoriteExercises,
        _controller.exerciseCount,
      ),
    );
    _programs = ValueNotifier(
      _FavoriteCategory(_controller.favoritePrograms, _controller.programCount),
    );
    _articles = ValueNotifier(
      _FavoriteCategory(_controller.favoriteArticles, _controller.articleCount),
    );
    _controller.addListener(_handleFavoritesChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_handleFavoritesChanged);
    _exercises.dispose();
    _programs.dispose();
    _articles.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _handleFavoritesChanged() {
    if (!mounted) return;

    _updateCategory(
      _exercises,
      _controller.favoriteExercises,
      _controller.exerciseCount,
      (item) => item.id,
    );
    _updateCategory(
      _programs,
      _controller.favoritePrograms,
      _controller.programCount,
      (item) => item.id,
    );
    _updateCategory(
      _articles,
      _controller.favoriteArticles,
      _controller.articleCount,
      (item) => item.id,
    );
  }

  void _updateCategory<T>(
    ValueNotifier<_FavoriteCategory<T>> notifier,
    List<T> items,
    int count,
    Object Function(T) idOf,
  ) {
    final previous = notifier.value;
    // Demo modellerinin içeriği sabittir; üyelik ve sıra ID ile karşılaştırılır.
    if (previous.count == count && previous.items.length == items.length) {
      bool hasSameItems = true;
      for (var index = 0; index < items.length; index++) {
        if (idOf(previous.items[index]) != idOf(items[index])) {
          hasSameItems = false;
          break;
        }
      }
      if (hasSameItems) return;
    }
    notifier.value = _FavoriteCategory(items, count);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_strings.favorites), centerTitle: true),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeSlideAnimation(child: _buildHeader()),
                  const SizedBox(height: 20),
                  FadeSlideAnimation(
                    delay: AppAnimationDuration.staggerInterval,
                    child: _buildSummaryCard(),
                  ),
                  const SizedBox(height: 20),
                  FadeSlideAnimation(
                    delay: AppAnimationDuration.staggerInterval * 2,
                    child: _buildTabBar(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  ValueListenableBuilder<_FavoriteCategory<ExerciseDetail>>(
                    valueListenable: _exercises,
                    builder: (context, value, child) =>
                        _buildExerciseFavorites(value.items),
                  ),
                  ValueListenableBuilder<_FavoriteCategory<WorkoutTemplate>>(
                    valueListenable: _programs,
                    builder: (context, value, child) =>
                        _buildProgramFavorites(value.items),
                  ),
                  ValueListenableBuilder<_FavoriteCategory<FitnessArticle>>(
                    valueListenable: _articles,
                    builder: (context, value, child) =>
                        _buildArticleFavorites(value.items),
                  ),
                ],
              ),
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
            child: ValueListenableBuilder<_FavoriteCategory<ExerciseDetail>>(
              valueListenable: _exercises,
              builder: (context, value, child) => _FavoriteSummaryItem(
                icon: Icons.fitness_center_rounded,
                title: _strings.savedExercises,
                count: value.count,
                onTap: () => _selectTab(0),
              ),
            ),
          ),
          _buildSummaryDivider(),
          Expanded(
            child: ValueListenableBuilder<_FavoriteCategory<WorkoutTemplate>>(
              valueListenable: _programs,
              builder: (context, value, child) => _FavoriteSummaryItem(
                icon: Icons.assignment_outlined,
                title: _strings.savedPrograms,
                count: value.count,
                onTap: () => _selectTab(1),
              ),
            ),
          ),
          _buildSummaryDivider(),
          Expanded(
            child: ValueListenableBuilder<_FavoriteCategory<FitnessArticle>>(
              valueListenable: _articles,
              builder: (context, value, child) => _FavoriteSummaryItem(
                icon: Icons.menu_book_rounded,
                title: _strings.savedArticles,
                count: value.count,
                onTap: () => _selectTab(2),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _selectTab(int index) {
    if (_tabController.index == index) return;
    _tabController.animateTo(
      index,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.pageTransition,
      curve: AppAnimationCurve.smooth,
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

  Widget _buildExerciseFavorites(List<ExerciseDetail> exercises) {
    if (exercises.isEmpty) {
      return _buildEmptyState(_strings.noFavoriteExercises);
    }

    final indices = <Key, int>{
      for (var index = 0; index < exercises.length; index++)
        ValueKey(exercises[index].id): index * 2,
    };

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      key: const PageStorageKey('exercises_favorites'),
      findChildIndexCallback: (key) => indices[key],
      itemCount: exercises.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final ExerciseDetail detail = exercises[index];

        final String subtitle = [
          if (detail.exercise.muscleGroup != null)
            detail.exercise.muscleGroup!.title,
          detail.equipment.title,
        ].join(' · ');

        return FadeSlideAnimation(
          key: ValueKey(detail.id),
          delay: AppAnimationDuration.staggerInterval * (index > 3 ? 3 : index),
          child: ScaleTapAnimation(
            pressedScale: 0.97,
            child: _FavoriteListItem(
              icon: Icons.fitness_center_rounded,
              title: detail.exercise.name,
              subtitle: subtitle,
              onTap: () => _openExercise(detail),
              isFavorite: () => _controller.isExerciseFavorite(detail.id),
              onFavoriteTap: () => _controller.toggleExercise(detail.id),
            ),
          ),
        );
      },
    );
  }

  // Favori programlar

  Widget _buildProgramFavorites(List<WorkoutTemplate> programs) {
    if (programs.isEmpty) {
      return _buildEmptyState(_strings.noFavoritePrograms);
    }

    final indices = <Key, int>{
      for (var index = 0; index < programs.length; index++)
        ValueKey(programs[index].id): index * 2,
    };

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      key: const PageStorageKey('programs_favorites'),
      findChildIndexCallback: (key) => indices[key],
      itemCount: programs.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final WorkoutTemplate program = programs[index];

        return FadeSlideAnimation(
          key: ValueKey(program.id),
          delay: AppAnimationDuration.staggerInterval * (index > 3 ? 3 : index),
          child: ScaleTapAnimation(
            pressedScale: 0.97,
            child: _FavoriteListItem(
              icon: Icons.assignment_outlined,
              title: program.title,
              subtitle:
                  '${program.difficulty.title} · '
                  '${program.daysPerWeek} ${_strings.daysPerWeek}',
              onTap: () => _openProgram(program),
              isFavorite: () => _controller.isProgramFavorite(program.id),
              onFavoriteTap: () => _controller.toggleProgram(program.id),
            ),
          ),
        );
      },
    );
  }

  // Favori makaleler

  Widget _buildArticleFavorites(List<FitnessArticle> articles) {
    if (articles.isEmpty) {
      return _buildEmptyState(_strings.noFavoriteArticles);
    }

    final indices = <Key, int>{
      for (var index = 0; index < articles.length; index++)
        ValueKey(articles[index].id): index * 2,
    };

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      key: const PageStorageKey('articles_favorites'),
      findChildIndexCallback: (key) => indices[key],
      itemCount: articles.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final FitnessArticle article = articles[index];

        return FadeSlideAnimation(
          key: ValueKey(article.id),
          delay: AppAnimationDuration.staggerInterval * (index > 3 ? 3 : index),
          child: ScaleTapAnimation(
            pressedScale: 0.97,
            child: _FavoriteListItem(
              icon: Icons.menu_book_rounded,
              title: article.title,
              subtitle: _strings.articleMetadata(
                article.category.title,
                article.readingTimeMinutes,
              ),
              onTap: () => _openArticle(article),
              isFavorite: () => _controller.isArticleFavorite(article.id),
              onFavoriteTap: () => _controller.toggleArticle(article.id),
            ),
          ),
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
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0.70, end: 1.0),
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppAnimationDuration.slow,
              curve: AppAnimationCurve.softBounce,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: Icon(
                Icons.bookmark_border_rounded,
                color: theme.colorScheme.primary,
                size: 64,
              ),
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
    Navigator.of(
      context,
    ).push(AppPageTransition<void>(page: ExerciseDetailPage(detail: detail)));
  }

  void _openProgram(WorkoutTemplate program) {
    Navigator.of(context).push(
      AppPageTransition<void>(
        page: WorkoutTemplateDetailPage(program: program),
      ),
    );
  }

  void _openArticle(FitnessArticle article) {
    Navigator.of(context).push(
      AppPageTransition<void>(page: FitnessArticleDetailPage(article: article)),
    );
  }
}

// Kategori verisinin değişmez liste kopyası.
class _FavoriteCategory<T> {
  _FavoriteCategory(List<T> items, this.count)
    : items = List<T>.unmodifiable(items);

  final List<T> items;
  final int count;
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

    return ScaleTapAnimation(
      pressedScale: 0.95,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 26),
              const SizedBox(height: 8),
              TweenAnimationBuilder<int>(
                tween: IntTween(begin: 0, end: count),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppAnimationDuration.achievement,
                curve: AppAnimationCurve.entrance,
                builder: (context, value, child) => Text(
                  '$value',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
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
