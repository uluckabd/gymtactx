import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:flutter/material.dart';
import 'package:gymtactx/features/explore/widget/explore_filter_dropdown.dart';
import 'package:gymtactx/product/widgets/app_search_field.dart';
import 'package:gymtactx/features/explore/core/search_debounce.dart';
import 'package:gymtactx/features/explore/view/exercise_detail_page.dart';
import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/app_page_transition.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import '../data/explore_mock_data.dart';
import '../model/exercise_detail.dart';
import '../widget/exercise_library_card.dart';

class ExerciseLibraryPage extends StatefulWidget {
  const ExerciseLibraryPage({super.key, this.initialMuscleGroup});

  final MuscleGroup? initialMuscleGroup;

  @override
  State<ExerciseLibraryPage> createState() => _ExerciseLibraryPageState();
}

class _ExerciseLibraryPageState extends State<ExerciseLibraryPage> {
  final AppStrings _strings = const AppStrings();

  final ExploreMockData _mockData = const ExploreMockData();

  final TextEditingController _searchController = TextEditingController();

  final double _pagePadding = 16;
  final double _sectionSpacing = 20;

  String _searchQuery = '';
  final _searchDebounce = SearchDebounce();
  late List<ExerciseDetail> _filteredExercises;
  Map<Key, int> _exerciseIndices = {};

  MuscleGroup? _selectedMuscleGroup;
  ExerciseEquipment? _selectedEquipment;
  ExerciseDifficulty? _selectedDifficulty;

  bool _isFilterExpanded = true;

  void _refreshExercises() {
    _filteredExercises = _mockData.filterExercises(
      query: _searchQuery,
      muscleGroup: _selectedMuscleGroup,
      equipment: _selectedEquipment,
      difficulty: _selectedDifficulty,
    );
    _exerciseIndices = {
      for (int index = 0; index < _filteredExercises.length; index++)
        ValueKey(_filteredExercises[index].id): index,
    };
  }

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _selectedMuscleGroup != null ||
      _selectedEquipment != null ||
      _selectedDifficulty != null;

  @override
  void initState() {
    super.initState();
    ExerciseCatalog.shared.addListener(_catalogChanged);

    _selectedMuscleGroup = widget.initialMuscleGroup;
    _refreshExercises();
  }

  void _catalogChanged() => setState(_refreshExercises);

  @override
  void dispose() {
    ExerciseCatalog.shared.removeListener(_catalogChanged);
    _searchDebounce.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<ExerciseDetail> exercises = _filteredExercises;

    return Scaffold(
      appBar: AppBar(title: Text(_strings.exerciseLibrary)),
      body: SafeArea(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: EdgeInsets.all(_pagePadding),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    FadeSlideAnimation(child: _buildHeader()),
                    SizedBox(height: _sectionSpacing),
                    FadeSlideAnimation(
                      delay: AppAnimationDuration.staggerInterval * 1,
                      child: _buildSearchField(),
                    ),
                    const SizedBox(height: 16),
                    FadeSlideAnimation(
                      delay: AppAnimationDuration.staggerInterval * 2,
                      child: _buildFilterCard(),
                    ),
                    SizedBox(height: _sectionSpacing),
                    FadeSlideAnimation(
                      delay: AppAnimationDuration.staggerInterval * 3,
                      child: _buildResultsHeader(exercises.length),
                    ),
                  ],
                ),
              ),
            ),
            if (exercises.isEmpty)
              SliverToBoxAdapter(
                child: FadeSlideAnimation(child: _buildEmptyState()),
              )
            else
              SliverPadding(
                padding: EdgeInsets.only(
                  left: _pagePadding,
                  right: _pagePadding,
                  bottom: _pagePadding,
                ),
                sliver: _buildExerciseList(exercises),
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
          _strings.exerciseLibraryTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _strings.exerciseLibraryDescription,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildSearchField() {
    return AppSearchField(
      controller: _searchController,
      hintText: _strings.searchExercise,
      onChanged: _onSearchChanged,
      onSubmitted: (_) {
        _applySearchImmediately();
        FocusScope.of(context).unfocus();
      },
      onClear: _clearSearch,
      animateClear: false,
    );
  }

  Widget _buildFilterCard() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFilterHeader(),
          AnimatedSize(
            duration: MediaQuery.disableAnimationsOf(context)
                ? Duration.zero
                : AppAnimationDuration.normal,
            curve: AppAnimationCurve.smooth,
            alignment: Alignment.topCenter,
            child: _isFilterExpanded
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      _buildMuscleGroupFilter(),
                      const SizedBox(height: 12),
                      _buildEquipmentAndDifficultyFilters(),
                    ],
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterHeader() {
    final theme = Theme.of(context);

    return Row(
      children: [
        Icon(Icons.tune_rounded, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            _strings.filters,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: _searchController,
          builder: (context, value, child) {
            final canClearFiltersOrSearch =
                _hasActiveFilters || value.text.isNotEmpty;
            return ScaleTapAnimation(
              isEnabled: canClearFiltersOrSearch,
              pressedScale: 0.94,
              child: TextButton(
                onPressed: canClearFiltersOrSearch ? _clearAllFilters : null,
                child: Text(_strings.clearFilters),
              ),
            );
          },
        ),
        ScaleTapAnimation(
          pressedScale: 0.92,
          child: IconButton(
            onPressed: _toggleFilters,
            icon: AnimatedRotation(
              turns: _isFilterExpanded ? 0.5 : 0,
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : AppAnimationDuration.normal,
              curve: AppAnimationCurve.smooth,
              child: const Icon(Icons.keyboard_arrow_down_rounded),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMuscleGroupFilter() {
    return ExploreFilterDropdown<MuscleGroup>(
      label: _strings.muscleGroup,
      allLabel: _strings.filterAll,
      value: _selectedMuscleGroup,
      values: MuscleGroup.values,
      titleBuilder: (muscleGroup) => muscleGroup.title,
      onChanged: (value) {
        if (_selectedMuscleGroup == value) return;
        _searchDebounce.cancel();
        setState(() {
          _selectedMuscleGroup = value;
          _searchQuery = _searchController.text.trim();
          _refreshExercises();
        });
      },
    );
  }

  Widget _buildEquipmentAndDifficultyFilters() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: _buildEquipmentFilter()),
        const SizedBox(width: 12),
        Expanded(child: _buildDifficultyFilter()),
      ],
    );
  }

  Widget _buildEquipmentFilter() {
    return ExploreFilterDropdown<ExerciseEquipment>(
      label: _strings.equipment,
      allLabel: _strings.filterAll,
      value: _selectedEquipment,
      values: ExerciseEquipment.values,
      titleBuilder: (equipment) => equipment.title,
      onChanged: (value) {
        if (_selectedEquipment == value) return;
        _searchDebounce.cancel();
        setState(() {
          _selectedEquipment = value;
          _searchQuery = _searchController.text.trim();
          _refreshExercises();
        });
      },
    );
  }

  Widget _buildDifficultyFilter() {
    return ExploreFilterDropdown<ExerciseDifficulty>(
      label: _strings.difficultyLevel,
      allLabel: _strings.filterAll,
      value: _selectedDifficulty,
      values: ExerciseDifficulty.values,
      titleBuilder: (difficulty) => difficulty.title,
      onChanged: (value) {
        if (_selectedDifficulty == value) return;
        _searchDebounce.cancel();
        setState(() {
          _selectedDifficulty = value;
          _searchQuery = _searchController.text.trim();
          _refreshExercises();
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
            _strings.exercises,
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
            _strings.matchingExercises(count),
            key: ValueKey(count),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseList(List<ExerciseDetail> exercises) {
    final indices = _exerciseIndices;
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final ExerciseDetail detail = exercises[index];

          return FadeSlideAnimation(
            key: ValueKey(detail.id),
            delay:
                AppAnimationDuration.staggerInterval * (index > 3 ? 3 : index),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ScaleTapAnimation(
                pressedScale: 0.97,
                child: ExerciseLibraryCard(
                  detail: detail,
                  onTap: () => _openExerciseDetail(detail),
                ),
              ),
            ),
          );
        },
        childCount: exercises.length,
        findChildIndexCallback: (key) => indices[key],
      ),
    );
  }

  Widget _buildEmptyState() {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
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
              Icons.search_off_rounded,
              size: 54,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _strings.noMatchingExercises,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          ScaleTapAnimation(
            pressedScale: 0.94,
            child: TextButton(
              onPressed: _clearAllFilters,
              child: Text(_strings.clearFilters),
            ),
          ),
        ],
      ),
    );
  }

  void _onSearchChanged(String value) {
    _searchDebounce.cancel();

    final query = value.trim();

    if (query == _searchQuery) return;

    if (query.isEmpty) {
      _applySearchImmediately();
      return;
    }

    _searchDebounce.schedule(() {
      if (!mounted) return;

      _applySearchImmediately();
    });
  }

  void _applySearchImmediately() {
    _searchDebounce.cancel();

    if (!mounted) return;

    final query = _searchController.text.trim();

    if (query == _searchQuery) return;

    setState(() {
      _searchQuery = query;
      _refreshExercises();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _applySearchImmediately();
  }

  void _toggleFilters() {
    setState(() {
      _isFilterExpanded = !_isFilterExpanded;
    });
  }

  void _clearAllFilters() {
    _searchDebounce.cancel();
    _searchController.clear();
    if (!_hasActiveFilters) return;

    setState(() {
      _searchQuery = '';
      _selectedMuscleGroup = null;
      _selectedEquipment = null;
      _selectedDifficulty = null;
      _refreshExercises();
    });
  }

  void _openExerciseDetail(ExerciseDetail detail) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push<void>(
      AppPageTransition<void>(page: ExerciseDetailPage(detail: detail)),
    );
  }
}
