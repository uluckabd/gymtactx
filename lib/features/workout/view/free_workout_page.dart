import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';
import '../data/workout_exercise_library.dart';
import '../model/workout_exercise.dart';
import '../model/workout_session.dart';
import '../model/workout_set.dart';

class FreeWorkoutPage extends StatefulWidget {
  const FreeWorkoutPage({super.key});

  @override
  State<FreeWorkoutPage> createState() => _FreeWorkoutPageState();
}

class _FreeWorkoutPageState extends State<FreeWorkoutPage> {
  final _strings = const AppStrings();
  final _library = const WorkoutExerciseLibrary();

  static const double _padding = 16;
  static const double _spacing = 16;
  static const double _itemSpacing = 10;

  late final TextEditingController _nameController;

  final TextEditingController _searchController = TextEditingController();

  final _searchText = ValueNotifier('');
  late final ValueNotifier<bool> _hasWorkoutName;

  (String, ExerciseCategory?, MuscleGroup?)? _appliedFilters;
  late List<Exercise> _cachedExercises;

  final List<Exercise> _selectedExercises = [];

  ExerciseCategory? _selectedCategory;
  MuscleGroup? _selectedMuscleGroup;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(text: _strings.freeWorkout);
    _hasWorkoutName = ValueNotifier(_nameController.text.trim().isNotEmpty);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    _searchText.dispose();
    _hasWorkoutName.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_strings.freeWorkout)),
      body: _buildBody(),
      bottomNavigationBar: _buildStartButton(),
    );
  }

  Widget _buildBody() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildWorkoutInformation(),
            const SizedBox(height: _spacing),
            _buildLibraryTitle(),
            const SizedBox(height: _itemSpacing),
            _buildSearchField(),
            const SizedBox(height: _itemSpacing),
            _buildFilters(),
            const SizedBox(height: _itemSpacing),
            Expanded(
              child: ValueListenableBuilder<String>(
                valueListenable: _searchText,
                builder: (context, query, child) => _buildExerciseList(query),
              ),
            ),
            if (_selectedExercises.isNotEmpty) ...[
              const SizedBox(height: _spacing),
              _buildSelectedExercises(),
            ],
          ],
        ),
      ),
    );
  }

  // Antrenman bilgileri

  Widget _buildWorkoutInformation() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(_padding),
      decoration: _buildCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_strings.workoutName, style: theme.textTheme.titleSmall),
          const SizedBox(height: _itemSpacing),
          TextField(
            controller: _nameController,
            textInputAction: TextInputAction.done,
            onChanged: (value) =>
                _hasWorkoutName.value = value.trim().isNotEmpty,
          ),
          const SizedBox(height: _itemSpacing),
          Row(
            children: [
              Icon(
                Icons.layers_outlined,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                _strings.selectedExerciseTotal(_selectedExercises.length),
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLibraryTitle() {
    return Text(
      _strings.exerciseLibrary,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
    );
  }

  // Hareket arama

  Widget _buildSearchField() {
    return ValueListenableBuilder<String>(
      valueListenable: _searchText,
      builder: (context, query, child) {
        return TextField(
          controller: _searchController,
          onChanged: (value) => _searchText.value = value,
          decoration: InputDecoration(
            hintText: _strings.searchExercise,
            prefixIcon: const Icon(Icons.search),
            suffixIcon: query.isNotEmpty
                ? IconButton(
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.close),
                  )
                : null,
          ),
        );
      },
    );
  }

  void _clearSearch() {
    _searchController.clear();
    _searchText.value = '';
  }

  // Kategori ve kas grubu filtreleri

  Widget _buildFilters() {
    return Row(
      children: [
        Expanded(child: _buildCategoryFilter()),
        const SizedBox(width: _itemSpacing),
        Expanded(child: _buildMuscleGroupFilter()),
      ],
    );
  }

  Widget _buildCategoryFilter() {
    return DropdownButtonFormField<ExerciseCategory>(
      value: _selectedCategory,
      isExpanded: true,
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.category_outlined),
        isDense: true,
      ),
      items: [
        DropdownMenuItem<ExerciseCategory>(
          value: null,
          child: Text(_strings.filterAll),
        ),
        ...ExerciseCategory.values.map(
          (category) => DropdownMenuItem(
            value: category,
            child: Text(category.title, overflow: TextOverflow.ellipsis),
          ),
        ),
      ],
      onChanged: (category) {
        if (_selectedCategory == category) return;
        setState(() {
          _selectedCategory = category;
        });
      },
    );
  }

  Widget _buildMuscleGroupFilter() {
    return DropdownButtonFormField<MuscleGroup>(
      value: _selectedMuscleGroup,
      isExpanded: true,
      decoration: const InputDecoration(
        prefixIcon: Icon(Icons.fitness_center),
        isDense: true,
      ),
      items: [
        DropdownMenuItem<MuscleGroup>(
          value: null,
          child: Text(_strings.filterAll),
        ),
        ...MuscleGroup.values.map(
          (muscleGroup) => DropdownMenuItem(
            value: muscleGroup,
            child: Text(muscleGroup.title),
          ),
        ),
      ],
      onChanged: (muscleGroup) {
        if (_selectedMuscleGroup == muscleGroup) return;
        setState(() {
          _selectedMuscleGroup = muscleGroup;
        });
      },
    );
  }

  // Hareket listesi

  Widget _buildExerciseList(String query) {
    final exercises = _getFilteredExercises(query);

    if (exercises.isEmpty) {
      return Center(
        child: Text(_strings.noMatchingExercises, textAlign: TextAlign.center),
      );
    }

    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: exercises.length,
      separatorBuilder: (context, index) {
        return const SizedBox(height: _itemSpacing);
      },
      itemBuilder: (context, index) {
        final exercise = exercises[index];

        return _SelectableExerciseCard(
          exercise: exercise,
          isSelected: _isSelected(exercise),
          onTap: () => _toggleExercise(exercise),
        );
      },
    );
  }

  List<Exercise> _getFilteredExercises(String searchText) {
    final query = searchText.trim().toLowerCase();
    final filters = (query, _selectedCategory, _selectedMuscleGroup);
    if (_appliedFilters == filters) return _cachedExercises;

    _cachedExercises = _library.exercises.where((exercise) {
      final matchesSearch = exercise.name.toLowerCase().contains(query);

      final matchesCategory =
          _selectedCategory == null || exercise.category == _selectedCategory;

      final matchesMuscleGroup =
          _selectedMuscleGroup == null ||
          exercise.muscleGroup == _selectedMuscleGroup;

      return matchesSearch && matchesCategory && matchesMuscleGroup;
    }).toList();
    _appliedFilters = filters;
    return _cachedExercises;
  }

  bool _isSelected(Exercise exercise) {
    return _selectedExercises.any((item) => item.name == exercise.name);
  }

  void _toggleExercise(Exercise exercise) {
    setState(() {
      if (_isSelected(exercise)) {
        _selectedExercises.removeWhere((item) => item.name == exercise.name);
      } else {
        _selectedExercises.add(exercise);
      }
    });
  }

  // Seçilen hareketler

  Widget _buildSelectedExercises() {
    return Container(
      decoration: _buildCardDecoration(),
      child: ExpansionTile(
        initiallyExpanded: false,
        title: Text(
          _strings.selectedExercisesTitle(_selectedExercises.length),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        children: [
          SizedBox(
            height: 160,
            child: ReorderableListView.builder(
              padding: const EdgeInsets.only(bottom: 8),
              buildDefaultDragHandles: false,
              itemCount: _selectedExercises.length,
              onReorder: _handleReorder,
              itemBuilder: (context, index) {
                final exercise = _selectedExercises[index];

                return _SelectedExerciseTile(
                  key: ValueKey(exercise.name),
                  exercise: exercise,
                  index: index,
                  onRemove: () => _toggleExercise(exercise),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _handleReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex--;
      }

      final exercise = _selectedExercises.removeAt(oldIndex);

      _selectedExercises.insert(newIndex, exercise);
    });
  }

  // Antrenmana başlama

  Widget _buildStartButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: SizedBox(
          height: 48,
          child: ValueListenableBuilder<bool>(
            valueListenable: _hasWorkoutName,
            child: Text(_strings.startWorkout),
            builder: (context, hasName, child) => ElevatedButton.icon(
              onPressed: hasName && _selectedExercises.isNotEmpty
                  ? _handleStartWorkout
                  : null,
              icon: const Icon(Icons.play_circle_outline),
              label: child!,
            ),
          ),
        ),
      ),
    );
  }

  bool get _canStart {
    return _selectedExercises.isNotEmpty &&
        _nameController.text.trim().isNotEmpty;
  }

  void _handleStartWorkout() {
    if (!_canStart) {
      return;
    }

    FocusScope.of(context).unfocus();

    final session = WorkoutSession(
      title: _nameController.text.trim(),
      type: WorkoutSessionType.free,
      exercises: _selectedExercises.map(_createWorkoutExercise).toList(),
    );

    Navigator.of(context).pop(session);
  }

  WorkoutExercise _createWorkoutExercise(Exercise exercise) {
    final setCount = exercise.setCount ?? 1;
    final repetitions = exercise.repetitionCount ?? 0;
    final durationSeconds = _getDurationSeconds(exercise);

    return WorkoutExercise(
      exercise: exercise,
      recommendedSetCount: setCount,
      recommendedRepetitions: repetitions,
      recommendedWeight: 0,
      recommendedDurationSeconds: durationSeconds,
      sets: List.generate(
        setCount,
        (index) => WorkoutSet(
          weight: 0,
          repetitions: repetitions,
          durationSeconds: durationSeconds,
        ),
      ),
    );
  }

  int _getDurationSeconds(Exercise exercise) {
    final duration = exercise.duration ?? 0;

    if (exercise.durationUnit == ExerciseDurationUnit.minute) {
      return duration * 60;
    }

    return duration;
  }

  BoxDecoration _buildCardDecoration() {
    final colorScheme = Theme.of(context).colorScheme;

    return BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      color: colorScheme.onSurface.withValues(alpha: 0.055),
      border: Border.all(color: colorScheme.outline.withValues(alpha: 0.25)),
    );
  }
}

// Kütüphanedeki hareket kartı

class _SelectableExerciseCard extends StatelessWidget {
  const _SelectableExerciseCard({
    required this.exercise,
    required this.isSelected,
    required this.onTap,
  });

  final Exercise exercise;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: isSelected
          ? colorScheme.primary.withValues(alpha: 0.08)
          : colorScheme.onSurface.withValues(alpha: 0.055),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: isSelected
              ? colorScheme.primary.withValues(alpha: 0.65)
              : colorScheme.outline.withValues(alpha: 0.25),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: _buildIcon(context),
        title: Text(exercise.name, style: theme.textTheme.titleSmall),
        subtitle: Text(
          exercise.muscleGroup?.title ?? exercise.category.title,
          style: theme.textTheme.bodySmall,
        ),
        trailing: Icon(
          isSelected ? Icons.check_circle : Icons.add_circle_outline,
          color: isSelected ? colorScheme.primary : colorScheme.outline,
        ),
      ),
    );
  }

  Widget _buildIcon(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: colorScheme.primary.withValues(alpha: 0.10),
      ),
      child: Icon(Icons.fitness_center, color: colorScheme.primary),
    );
  }
}

// Seçilen hareket satırı

class _SelectedExerciseTile extends StatelessWidget {
  const _SelectedExerciseTile({
    super.key,
    required this.exercise,
    required this.index,
    required this.onRemove,
  });

  final Exercise exercise;
  final int index;
  final VoidCallback onRemove;

  final _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListTile(
      dense: true,
      leading: ReorderableDragStartListener(
        index: index,
        child: Icon(Icons.drag_indicator, color: theme.colorScheme.primary),
      ),
      title: Text(exercise.name, style: theme.textTheme.titleSmall),
      trailing: IconButton(
        onPressed: onRemove,
        tooltip: _strings.removeExercise,
        icon: Icon(
          Icons.delete_outline,
          color: theme.colorScheme.error,
          size: 20,
        ),
      ),
    );
  }
}
