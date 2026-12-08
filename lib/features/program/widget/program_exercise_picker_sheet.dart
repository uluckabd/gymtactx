import 'package:flutter/material.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/program/controller/training_program_builder_controller.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class ProgramExercisePickerSheet extends StatefulWidget {
  const ProgramExercisePickerSheet({super.key, required this.controller});

  final TrainingProgramBuilderController controller;

  static Future<void> show(
    BuildContext context, {
    required TrainingProgramBuilderController controller,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: ProgramExercisePickerSheet(controller: controller),
        );
      },
    );
  }

  @override
  State<ProgramExercisePickerSheet> createState() =>
      _ProgramExercisePickerSheetState();
}

class _ProgramExercisePickerSheetState
    extends State<ProgramExercisePickerSheet> {
  static const _strings = AppStrings();

  final _searchController = TextEditingController();

  MuscleGroup? _selectedMuscleGroup;
  ExerciseCategory? _selectedCategory;

  TrainingProgramBuilderController get _controller => widget.controller;

  bool get _isRegionSelected => _selectedCategory != null;

  String get _regionTitle =>
      _selectedMuscleGroup?.title ?? _selectedCategory?.title ?? '';

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final keyboardHeight = MediaQuery.viewInsetsOf(context).bottom;

    final availableHeight = screenHeight - keyboardHeight;

    return SafeArea(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        height: availableHeight * (_isRegionSelected ? 0.65 : 0.37),
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          children: [
            _buildHeader(context),

            const SizedBox(height: 8),

            Expanded(
              child: _isRegionSelected
                  ? _buildExerciseSelection()
                  : _buildRegionSelection(context),
            ),
          ],
        ),
      ),
    );
  }

  // Pencere başlığı

  Widget _buildHeader(BuildContext context) {
    return Row(
      children: [
        if (_isRegionSelected)
          IconButton(
            onPressed: _backToRegions,
            icon: const Icon(Icons.arrow_back),
          ),

        Expanded(
          child: Text(
            _isRegionSelected
                ? _strings.programRegionExercises(_regionTitle)
                : _strings.programSelectMuscleGroup,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),

        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }

  // Kas bölgesi seçimi

  Widget _buildRegionSelection(BuildContext context) {
    return GridView.count(
      padding: EdgeInsets.zero,
      crossAxisCount: 3,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
      childAspectRatio: 2.6,
      children: [
        for (final muscle in MuscleGroup.values)
          _RegionCard(
            title: muscle.title,
            onTap: () => _selectMuscleGroup(muscle),
          ),

        for (final category in ExerciseCategory.values)
          if (category != ExerciseCategory.strength)
            _RegionCard(
              title: category.title,
              onTap: () => _selectCategory(category),
            ),
      ],
    );
  }

  void _selectMuscleGroup(MuscleGroup muscle) {
    _searchController.clear();

    setState(() {
      _selectedMuscleGroup = muscle;
      _selectedCategory = ExerciseCategory.strength;
    });
  }

  void _selectCategory(ExerciseCategory category) {
    _searchController.clear();

    setState(() {
      _selectedMuscleGroup = null;
      _selectedCategory = category;
    });
  }

  void _backToRegions() {
    FocusScope.of(context).unfocus();

    _searchController.clear();

    setState(() {
      _selectedMuscleGroup = null;
      _selectedCategory = null;
    });
  }

  // Hareket seçim ekranı

  Widget _buildExerciseSelection() {
    return Column(
      children: [
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            hintText: _strings.programExerciseSearchHint,
            prefixIcon: const Icon(Icons.search),
          ),
        ),

        const SizedBox(height: 12),

        Expanded(child: _buildExerciseList()),

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: _backToRegions,
            icon: const Icon(Icons.arrow_back),
            label: Text(_strings.programChooseAnotherRegion),
          ),
        ),

        const SizedBox(height: 8),

        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(_strings.programPickerDone),
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseList() {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _searchController,
        _controller.trainingDays,
        _controller.selectedDayIndex,
        _controller.catalog,
      ]),
      builder: (context, child) {
        final exercises = _getFilteredExercises();

        if (exercises.isEmpty) {
          return Center(child: Text(_strings.programNoExercises));
        }

        return ListView.separated(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          itemCount: exercises.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final exercise = exercises[index];

            final isAdded = _controller.containsExercise(exercise.id);

            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              leading: Icon(
                Icons.fitness_center_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              title: Text(exercise.name),
              subtitle: Text(
                exercise.muscleGroup?.title ?? exercise.category.title,
              ),
              trailing: IconButton(
                onPressed: isAdded
                    ? null
                    : () => _controller.addExercise(exercise),
                icon: Icon(
                  isAdded ? Icons.check_circle : Icons.add_circle_outline,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
            );
          },
        );
      },
    );
  }

  List<Exercise> _getFilteredExercises() {
    final query = _searchController.text.trim().toLowerCase();

    return _controller.catalog.details.map((detail) => detail.exercise).where((
      exercise,
    ) {
      final matchesCategory = exercise.category == _selectedCategory;

      final matchesMuscle =
          _selectedMuscleGroup == null ||
          exercise.muscleGroup == _selectedMuscleGroup;

      final matchesSearch = exercise.name.toLowerCase().contains(query);

      return matchesCategory && matchesMuscle && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

// Kas bölgesi seçim kartı

class _RegionCard extends StatelessWidget {
  const _RegionCard({required this.title, required this.onTap});

  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        minimumSize: Size.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: theme.textTheme.labelMedium,
      ),
    );
  }
}
