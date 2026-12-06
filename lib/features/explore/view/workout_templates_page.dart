import 'package:flutter/material.dart';
import 'package:gymtactx/features/explore/widget/explore_filter_dropdown.dart';
import 'package:gymtactx/product/widgets/app_search_field.dart';
import 'package:gymtactx/features/explore/core/search_debounce.dart';

import '../../../product/animation/app_animation_curve.dart';
import '../../../product/animation/app_animation_duration.dart';
import '../../../product/animation/app_page_transition.dart';
import '../../../product/animation/fade_slide_animation.dart';
import '../../../product/animation/scale_tap_animation.dart';
import '../../../product/language/app_strings.dart';
import '../data/explore_mock_data.dart';
import '../model/exercise_detail.dart';
import '../model/workout_template.dart';
import 'workout_template_detail_page.dart';

class WorkoutTemplatesPage extends StatefulWidget {
  const WorkoutTemplatesPage({super.key});

  @override
  State<WorkoutTemplatesPage> createState() => _WorkoutTemplatesPageState();
}

class _WorkoutTemplatesPageState extends State<WorkoutTemplatesPage> {
  final AppStrings _strings = const AppStrings();
  final ExploreMockData _mockData = const ExploreMockData();

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  final _searchDebounce = SearchDebounce();
  late List<WorkoutTemplate> _filteredPrograms;
  Map<Key, int> _programIndices = {};
  (String, ExerciseDifficulty?, WorkoutGoal?)? _appliedFilters;

  ExerciseDifficulty? _selectedDifficulty;
  WorkoutGoal? _selectedGoal;

  void _refreshPrograms() {
    final query = _searchQuery.trim();
    final filters = (query, _selectedDifficulty, _selectedGoal);
    if (_appliedFilters == filters) return;

    _filteredPrograms = _mockData.filterPrograms(
      query: query,
      difficulty: _selectedDifficulty,
      goal: _selectedGoal,
    );
    _programIndices = {
      for (int index = 0; index < _filteredPrograms.length; index++)
        ValueKey(_filteredPrograms[index].id): index,
    };
    _appliedFilters = filters;
  }

  @override
  void initState() {
    super.initState();
    _refreshPrograms();
  }

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _selectedDifficulty != null ||
      _selectedGoal != null;

  @override
  void dispose() {
    _searchDebounce.cancel();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<WorkoutTemplate> programs = _filteredPrograms;

    return Scaffold(
      appBar: AppBar(title: Text(_strings.readyPrograms)),
      body: SafeArea(
        child: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              sliver: SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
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
                      child: _buildFilters(),
                    ),
                    const SizedBox(height: 24),
                    FadeSlideAnimation(
                      delay: AppAnimationDuration.staggerInterval * 3,
                      child: _buildResultsHeader(programs.length),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              sliver: programs.isEmpty
                  ? SliverToBoxAdapter(
                      child: FadeSlideAnimation(
                        key: const ValueKey('empty_programs'),
                        child: _buildEmptyState(),
                      ),
                    )
                  : _buildProgramList(programs),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgramList(List<WorkoutTemplate> programs) {
    final programIndices = _programIndices;

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final program = programs[index];

          return FadeSlideAnimation(
            key: ValueKey(program.id),
            delay:
                AppAnimationDuration.staggerInterval * (index > 3 ? 3 : index),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: ScaleTapAnimation(
                pressedScale: 0.97,
                child: _WorkoutTemplateListItem(
                  program: program,
                  onTap: () => _openProgram(program),
                ),
              ),
            ),
          );
        },
        childCount: programs.length,
        findChildIndexCallback: (key) => programIndices[key],
      ),
    );
  }

  Widget _buildHeader() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _strings.workoutTemplatesTitle,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _strings.workoutTemplatesDescription,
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
      hintText: _strings.programSearchHint,
      onChanged: _onSearchChanged,
      onSubmitted: (_) {
        _applyPendingSearch();
        FocusScope.of(context).unfocus();
      },
      onClear: _clearSearch,
      showClear: _searchQuery.isNotEmpty,
    );
  }

  Widget _buildFilters() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Column(
        children: [
          Row(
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
                isEnabled: _hasActiveFilters,
                pressedScale: 0.94,
                child: TextButton(
                  onPressed: _hasActiveFilters ? _clearFilters : null,
                  child: Text(_strings.clearFilters),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ExploreFilterDropdown<ExerciseDifficulty>(
                  horizontalPadding: 10,
                  icon: null,
                  label: _strings.difficultyLevel,
                  allLabel: _strings.filterAll,
                  values: ExerciseDifficulty.values,
                  value: _selectedDifficulty,
                  titleBuilder: (difficulty) => difficulty.title,
                  onChanged: (value) {
                    if (_selectedDifficulty == value) return;
                    _searchDebounce.cancel();
                    setState(() {
                      _selectedDifficulty = value;
                      _refreshPrograms();
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ExploreFilterDropdown<WorkoutGoal>(
                  horizontalPadding: 10,
                  icon: null,
                  label: _strings.programGoal,
                  allLabel: _strings.filterAll,
                  values: WorkoutGoal.values,
                  value: _selectedGoal,
                  titleBuilder: (goal) => goal.title,
                  onChanged: (value) {
                    if (_selectedGoal == value) return;
                    _searchDebounce.cancel();
                    setState(() {
                      _selectedGoal = value;
                      _refreshPrograms();
                    });
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultsHeader(int count) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.readyPrograms,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        AnimatedSwitcher(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : AppAnimationDuration.counter,
          child: Text(
            _strings.matchingPrograms(count),
            key: ValueKey(count),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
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
              color: theme.colorScheme.primary,
              size: 48,
            ),
          ),
          const SizedBox(height: 12),
          Text(_strings.noProgramsFound, textAlign: TextAlign.center),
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

  void _onSearchChanged(String value) {
    if (_searchQuery == value) return;

    _searchDebounce.cancel();
    final hasSearchVisibilityChanged = _searchQuery.isEmpty != value.isEmpty;
    _searchQuery = value;

    if (value.trim().isEmpty) {
      setState(_refreshPrograms);
      return;
    }

    if (hasSearchVisibilityChanged) setState(() {});

    _searchDebounce.schedule(_applyPendingSearch);
  }

  void _applyPendingSearch() {
    _searchDebounce.cancel();
    if (!mounted) return;

    final filters = (_searchQuery.trim(), _selectedDifficulty, _selectedGoal);
    if (_appliedFilters == filters) return;

    setState(_refreshPrograms);
  }

  void _clearSearch() {
    _searchController.clear();
    _onSearchChanged('');
  }

  void _clearFilters() {
    _searchDebounce.cancel();
    _searchController.clear();
    if (!_hasActiveFilters) return;

    setState(() {
      _searchQuery = '';
      _selectedDifficulty = null;
      _selectedGoal = null;
      _refreshPrograms();
    });
  }

  void _openProgram(WorkoutTemplate program) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push<void>(
      AppPageTransition<void>(
        page: WorkoutTemplateDetailPage(program: program),
      ),
    );
  }
}

class _WorkoutTemplateListItem extends StatelessWidget {
  const _WorkoutTemplateListItem({required this.program, required this.onTap});

  final WorkoutTemplate program;
  final VoidCallback onTap;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.fitness_center_rounded,
                  color: theme.colorScheme.primary,
                  size: 30,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(child: _buildInformation(context)),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInformation(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          program.title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          program.difficulty.title,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _strings.programSchedule(program.daysPerWeek, program.durationWeeks),
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 4),
        Text(
          program.goal.title,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
