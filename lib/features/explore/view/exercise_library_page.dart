import 'package:flutter/material.dart';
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

  MuscleGroup? _selectedMuscleGroup;
  ExerciseEquipment? _selectedEquipment;
  ExerciseDifficulty? _selectedDifficulty;

  bool _isFilterExpanded = true;

  List<ExerciseDetail> get _filteredExercises {
    return _mockData.filterExercises(
      query: _searchQuery,
      muscleGroup: _selectedMuscleGroup,
      equipment: _selectedEquipment,
      difficulty: _selectedDifficulty,
    );
  }

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _selectedMuscleGroup != null ||
      _selectedEquipment != null ||
      _selectedDifficulty != null;

  @override
  void initState() {
    super.initState();

    _selectedMuscleGroup = widget.initialMuscleGroup;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<ExerciseDetail> exercises = _filteredExercises;

    return Scaffold(
      appBar: AppBar(title: Text(_strings.exerciseLibrary), centerTitle: true),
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
                    FadeSlideAnimation(
                      child: _buildHeader(),
                    ),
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
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onChanged: _onSearchChanged,
      onSubmitted: (_) => FocusScope.of(context).unfocus(),
      decoration: InputDecoration(
        hintText: _strings.exerciseSearchHint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _searchQuery.isNotEmpty
            ? ScaleTapAnimation(
                pressedScale: 0.90,
                child: IconButton(
                  onPressed: _clearSearch,
                  icon: const Icon(Icons.close_rounded),
                ),
              )
            : null,
      ),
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
        ScaleTapAnimation(
          enabled: _hasActiveFilters,
          pressedScale: 0.94,
          child: TextButton(
            onPressed: _hasActiveFilters ? _clearAllFilters : null,
            child: Text(_strings.clearFilters),
          ),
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
    return _ExerciseFilterDropdown<MuscleGroup>(
      label: _strings.muscleGroup,
      allLabel: _strings.allTime,
      value: _selectedMuscleGroup,
      values: MuscleGroup.values,
      titleBuilder: (muscleGroup) => muscleGroup.title,
      onChanged: (value) {
        setState(() {
          _selectedMuscleGroup = value;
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
    return _ExerciseFilterDropdown<ExerciseEquipment>(
      label: _strings.equipment,
      allLabel: _strings.allTime,
      value: _selectedEquipment,
      values: ExerciseEquipment.values,
      titleBuilder: (equipment) => equipment.title,
      onChanged: (value) {
        setState(() {
          _selectedEquipment = value;
        });
      },
    );
  }

  Widget _buildDifficultyFilter() {
    return _ExerciseFilterDropdown<ExerciseDifficulty>(
      label: _strings.difficultyLevel,
      allLabel: _strings.allTime,
      value: _selectedDifficulty,
      values: ExerciseDifficulty.values,
      titleBuilder: (difficulty) => difficulty.title,
      onChanged: (value) {
        setState(() {
          _selectedDifficulty = value;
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
            '$count ${_strings.exercisesFound}',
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
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final ExerciseDetail detail = exercises[index];

          return FadeSlideAnimation(
            key: ValueKey(detail.exercise.name),
            delay: AppAnimationDuration.staggerInterval * (index > 4 ? 4 : index),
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
        findChildIndexCallback: (key) {
          if (key is! ValueKey<String>) return null;
          final index = exercises.indexWhere(
            (detail) => detail.exercise.name == key.value,
          );
          return index < 0 ? null : index;
        },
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
            _strings.noExercisesFound,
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
    setState(() {
      _searchQuery = value;
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
  }

  void _toggleFilters() {
    setState(() {
      _isFilterExpanded = !_isFilterExpanded;
    });
  }

  void _clearAllFilters() {
    _searchController.clear();

    setState(() {
      _searchQuery = '';
      _selectedMuscleGroup = null;
      _selectedEquipment = null;
      _selectedDifficulty = null;
    });
  }

  void _openExerciseDetail(ExerciseDetail detail) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push<void>(
      AppPageTransition<void>(page: ExerciseDetailPage(detail: detail)),
    );
  }
}

class _ExerciseFilterDropdown<T extends Enum> extends StatelessWidget {
  const _ExerciseFilterDropdown({
    required this.label,
    required this.allLabel,
    required this.value,
    required this.values,
    required this.titleBuilder,
    required this.onChanged,
  });

  final String label;
  final String allLabel;

  final T? value;
  final List<T> values;

  final String Function(T) titleBuilder;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.normal,
          curve: AppAnimationCurve.smooth,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: value == null
                  ? theme.colorScheme.outline
                  : theme.colorScheme.primary,
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value?.index ?? -1,
              isExpanded: true,
              dropdownColor: theme.colorScheme.surface,
              icon: const Icon(Icons.keyboard_arrow_down_rounded),
              items: [
                DropdownMenuItem<int>(value: -1, child: Text(allLabel)),
                ...values.map(
                  (item) => DropdownMenuItem<int>(
                    value: item.index,
                    child: Text(
                      titleBuilder(item),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
              onChanged: (index) {
                if (index == null) return;

                if (index == -1) {
                  onChanged(null);
                  return;
                }

                onChanged(values.firstWhere((item) => item.index == index));
              },
            ),
          ),
        ),
      ],
    );
  }
}
