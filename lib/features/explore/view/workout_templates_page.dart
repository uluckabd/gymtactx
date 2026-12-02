import 'package:flutter/material.dart';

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

  ExerciseDifficulty? _selectedDifficulty;
  WorkoutGoal? _selectedGoal;

  List<WorkoutTemplate> get _filteredPrograms {
    return _mockData.filterPrograms(
      query: _searchQuery,
      difficulty: _selectedDifficulty,
      goal: _selectedGoal,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<WorkoutTemplate> programs = _filteredPrograms;

    return Scaffold(
      appBar: AppBar(title: Text(_strings.readyPrograms), centerTitle: true),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildSearchField(),
            const SizedBox(height: 16),
            _buildFilters(),
            const SizedBox(height: 24),
            _buildResultsHeader(programs.length),
            const SizedBox(height: 12),
            if (programs.isEmpty)
              _buildEmptyState()
            else
              ...programs.map(
                (program) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _WorkoutTemplateListItem(
                    program: program,
                    onTap: () => _openProgram(program),
                  ),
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
    return TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onChanged: (value) {
        setState(() {
          _searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: _strings.programSearchHint,
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();

                  setState(() {
                    _searchQuery = '';
                  });
                },
                icon: const Icon(Icons.close_rounded),
              )
            : null,
      ),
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
              TextButton(
                onPressed: _clearFilters,
                child: Text(_strings.clearFilters),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _ProgramFilter<ExerciseDifficulty>(
                  label: _strings.difficultyLevel,
                  allLabel: _strings.allTime,
                  values: ExerciseDifficulty.values,
                  value: _selectedDifficulty,
                  titleBuilder: (difficulty) => difficulty.title,
                  onChanged: (value) {
                    setState(() {
                      _selectedDifficulty = value;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ProgramFilter<WorkoutGoal>(
                  label: _strings.programGoal,
                  allLabel: _strings.allTime,
                  values: WorkoutGoal.values,
                  value: _selectedGoal,
                  titleBuilder: (goal) => goal.title,
                  onChanged: (value) {
                    setState(() {
                      _selectedGoal = value;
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
        Text(
          '$count ${_strings.programsFound}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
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
          Icon(
            Icons.search_off_rounded,
            color: theme.colorScheme.primary,
            size: 48,
          ),
          const SizedBox(height: 12),
          Text(_strings.noProgramsFound, textAlign: TextAlign.center),
          TextButton(
            onPressed: _clearFilters,
            child: Text(_strings.clearFilters),
          ),
        ],
      ),
    );
  }

  void _clearFilters() {
    _searchController.clear();

    setState(() {
      _searchQuery = '';
      _selectedDifficulty = null;
      _selectedGoal = null;
    });
  }

  void _openProgram(WorkoutTemplate program) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => WorkoutTemplateDetailPage(program: program),
      ),
    );
  }
}

class _ProgramFilter<T extends Enum> extends StatelessWidget {
  const _ProgramFilter({
    required this.label,
    required this.allLabel,
    required this.values,
    required this.value,
    required this.titleBuilder,
    required this.onChanged,
  });

  final String label;
  final String allLabel;

  final List<T> values;
  final T? value;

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
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value?.index ?? -1,
              isExpanded: true,
              dropdownColor: theme.colorScheme.surface,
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

                onChanged(index == -1 ? null : values[index]);
              },
            ),
          ),
        ),
      ],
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
          '${program.daysPerWeek} ${_strings.daysPerWeek}'
          ' · ${program.durationWeeks} ${_strings.week}',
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
