import 'package:flutter/material.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise_detail.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise_library_category.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class ExerciseCreatePage extends StatefulWidget {
  const ExerciseCreatePage({super.key, required this.category});

  final ExerciseLibraryCategory category;

  @override
  State<ExerciseCreatePage> createState() => _ExerciseCreatePageState();
}

class _ExerciseCreatePageState extends State<ExerciseCreatePage> {
  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _spacing = 16;

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _instructionsController = TextEditingController();

  late final ValueNotifier<ExerciseCategory> _selectedCategory;

  late MuscleGroup _selectedMuscleGroup;

  ExerciseEquipment _equipment = ExerciseEquipment.values.first;

  ExerciseDifficulty _difficulty = ExerciseDifficulty.values.first;

  @override
  void initState() {
    super.initState();

    _selectedCategory = ValueNotifier(
      widget.category.exerciseCategory ?? ExerciseCategory.strength,
    );

    _selectedMuscleGroup = widget.category.muscleGroup ?? MuscleGroup.chest;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_strings.libraryAddExercise)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(_padding),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildNameField(),

                const SizedBox(height: _spacing),

                _buildCategoryFields(),

                const SizedBox(height: _spacing),

                _buildEquipmentField(),

                const SizedBox(height: _spacing),

                _buildDifficultyField(),

                const SizedBox(height: _spacing),

                _buildDescriptionField(),

                const SizedBox(height: _spacing),

                _buildInstructionsField(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom == 0
          ? _buildSaveButton()
          : null,
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.words,
      decoration: InputDecoration(
        labelText: _strings.libraryExerciseName,
        prefixIcon: const Icon(Icons.fitness_center),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return _strings.libraryExerciseNameRequired;
        }

        return null;
      },
    );
  }

  Widget _buildCategoryFields() {
    return ValueListenableBuilder<ExerciseCategory>(
      valueListenable: _selectedCategory,
      builder: (context, category, child) {
        return Column(
          children: [
            DropdownButtonFormField<ExerciseCategory>(
              value: category,
              isExpanded: true,
              decoration: InputDecoration(
                labelText: _strings.libraryExerciseCategory,
              ),
              items: ExerciseCategory.values.map((item) {
                return DropdownMenuItem(value: item, child: Text(item.title));
              }).toList(),
              onChanged: widget.category.exerciseCategory != null
                  ? null
                  : (value) {
                      if (value != null) {
                        _selectedCategory.value = value;
                      }
                    },
            ),

            if (category == ExerciseCategory.strength) ...[
              const SizedBox(height: _spacing),

              DropdownButtonFormField<MuscleGroup>(
                value: _selectedMuscleGroup,
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: _strings.libraryMuscleGroup,
                ),
                items: MuscleGroup.values.map((group) {
                  return DropdownMenuItem(
                    value: group,
                    child: Text(group.title),
                  );
                }).toList(),
                onChanged: widget.category.muscleGroup != null
                    ? null
                    : (value) {
                        if (value != null) {
                          _selectedMuscleGroup = value;
                        }
                      },
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildEquipmentField() {
    return DropdownButtonFormField<ExerciseEquipment>(
      value: _equipment,
      isExpanded: true,
      decoration: InputDecoration(labelText: _strings.libraryExerciseEquipment),
      items: ExerciseEquipment.values.map((item) {
        return DropdownMenuItem(value: item, child: Text(item.title));
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _equipment = value;
        }
      },
    );
  }

  Widget _buildDifficultyField() {
    return DropdownButtonFormField<ExerciseDifficulty>(
      value: _difficulty,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: _strings.libraryExerciseDifficulty,
      ),
      items: ExerciseDifficulty.values.map((item) {
        return DropdownMenuItem(value: item, child: Text(item.title));
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          _difficulty = value;
        }
      },
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      maxLines: 3,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: _strings.libraryExerciseDescription,
        alignLabelWithHint: true,
      ),
    );
  }

  Widget _buildInstructionsField() {
    return TextFormField(
      controller: _instructionsController,
      maxLines: 4,
      decoration: InputDecoration(
        labelText: _strings.libraryExerciseInstructions,
        alignLabelWithHint: true,
      ),
    );
  }

  Widget _buildSaveButton() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: SizedBox(
          height: 48,
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _saveExercise,
            icon: const Icon(Icons.check),
            label: Text(_strings.librarySaveExercise),
          ),
        ),
      ),
    );
  }

  void _saveExercise() {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final id = 'custom_${DateTime.now().microsecondsSinceEpoch}';

    final exercise = Exercise(
      id: id,
      name: _nameController.text.trim(),
      category: _selectedCategory.value,
      muscleGroup: _selectedCategory.value == ExerciseCategory.strength
          ? _selectedMuscleGroup
          : null,
    );

    final instructions = _instructionsController.text
        .split('\n')
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    final detail = ExerciseDetail(
      id: id,
      exercise: exercise,
      description: _descriptionController.text.trim(),
      equipment: _equipment,
      difficulty: _difficulty,
      instructions: List.unmodifiable(instructions),
    );

    Navigator.of(context).pop(detail);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _instructionsController.dispose();
    _selectedCategory.dispose();

    super.dispose();
  }
}
