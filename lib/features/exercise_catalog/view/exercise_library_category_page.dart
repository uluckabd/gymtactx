import 'package:flutter/material.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_library_category_repository.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise_detail.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise_library_category.dart';
import 'package:gymtactx/features/exercise_catalog/view/exercise_create_page.dart';
import 'package:gymtactx/features/explore/view/exercise_detail_page.dart';
import 'package:gymtactx/features/explore/widget/exercise_library_card.dart';
import 'package:gymtactx/product/constants/program_icons.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class ExerciseLibraryCategoryPage extends StatefulWidget {
  const ExerciseLibraryCategoryPage({
    super.key,
    required this.category,
    required this.catalog,
    required this.categoryRepository,
  });

  final ExerciseLibraryCategory category;
  final ExerciseCatalog catalog;
  final ExerciseLibraryCategoryRepository categoryRepository;

  @override
  State<ExerciseLibraryCategoryPage> createState() =>
      _ExerciseLibraryCategoryPageState();
}

class _ExerciseLibraryCategoryPageState
    extends State<ExerciseLibraryCategoryPage> {
  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _spacing = 12;

  final _searchController = TextEditingController();

  late final Listenable _libraryListenable;

  @override
  void initState() {
    super.initState();

    _libraryListenable = Listenable.merge([
      widget.catalog,
      widget.categoryRepository,
      _searchController,
    ]);
  }

  ExerciseLibraryCategory get _category {
    return widget.categoryRepository.categories.firstWhere(
      (item) => item.id == widget.category.id,
      orElse: () => widget.category,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.title)),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(_padding),
          child: Column(
            children: [
              _buildHeader(),

              const SizedBox(height: _spacing),

              _buildSearchField(),

              const SizedBox(height: _spacing),

              Expanded(child: _buildExerciseList()),
            ],
          ),
        ),
      ),
    );
  }

  // Kategori bilgi kartı

  Widget _buildHeader() {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Column(
          children: [
            Row(
              children: [
                Icon(
                  ProgramIcons.resolve(_category.iconKey),
                  size: 36,
                  color: theme.colorScheme.primary,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    _category.title,
                    style: theme.textTheme.titleLarge,
                  ),
                ),

                ListenableBuilder(
                  listenable: _libraryListenable,
                  builder: (context, child) {
                    final count = widget.catalog.details
                        .where((detail) => _category.matches(detail.exercise))
                        .length;

                    return Text(
                      '$count ${_strings.templateExerciseCountLabel}',
                      style: theme.textTheme.bodySmall,
                    );
                  },
                ),
              ],
            ),

            const Divider(height: 24),

            SizedBox(
              width: double.infinity,
              height: 42,
              child: FilledButton.icon(
                onPressed: _addExercise,
                icon: const Icon(Icons.add),
                label: Text(_strings.libraryAddExercise),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: _searchController,
      decoration: InputDecoration(
        hintText: _strings.librarySearchExercise,
        prefixIcon: const Icon(Icons.search),
      ),
    );
  }

  // Dinamik hareket listesi

  Widget _buildExerciseList() {
    return ListenableBuilder(
      listenable: _libraryListenable,
      builder: (context, child) {
        final query = _searchController.text.trim().toLowerCase();

        final exercises = widget.catalog.details
            .where(
              (detail) =>
                  _category.matches(detail.exercise) &&
                  detail.exercise.name.toLowerCase().contains(query),
            )
            .toList();

        if (exercises.isEmpty) {
          return Center(child: Text(_strings.libraryEmptyExercises));
        }

        return ListView.builder(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          itemCount: exercises.length,
          itemBuilder: (context, index) {
            final detail = exercises[index];

            return Padding(
              key: ValueKey(detail.id),
              padding: const EdgeInsets.only(bottom: _spacing),
              child: ExerciseLibraryCard(
                detail: detail,
                onTap: () => _openExercise(detail),
              ),
            );
          },
        );
      },
    );
  }

  // Hareket detayına git

  void _openExercise(ExerciseDetail detail) {
    FocusScope.of(context).unfocus();

    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => ExerciseDetailPage(detail: detail),
      ),
    );
  }

  // Yeni hareket ekle

  Future<void> _addExercise() async {
    FocusScope.of(context).unfocus();

    final result = await Navigator.of(context).push<ExerciseDetail>(
      MaterialPageRoute<ExerciseDetail>(
        builder: (context) => ExerciseCreatePage(category: _category),
      ),
    );

    if (!mounted || result == null) return;

    final exists = widget.catalog.details.any(
      (detail) =>
          detail.id == result.id ||
          detail.exercise.name.trim().toLowerCase() ==
              result.exercise.name.trim().toLowerCase(),
    );

    if (exists) {
      _showMessage(_strings.libraryExerciseExists);
      return;
    }

    final currentCategory = _category;

    // Dinamik özel kategoriler için hareket ilişkisi

    if (!currentCategory.matches(result.exercise)) {
      final updatedCategory = currentCategory.copyWith(
        exerciseIds: {...currentCategory.exerciseIds, result.exercise.id},
      );

      final isUpdated = widget.categoryRepository.updateCategory(
        updatedCategory,
      );

      if (!isUpdated) {
        _showMessage(_strings.libraryExerciseSaveError);
        return;
      }
    }

    widget.catalog.replaceDetails([...widget.catalog.details, result]);

    _searchController.clear();

    _showMessage(_strings.libraryExerciseAdded);
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  void dispose() {
    _searchController.dispose();

    super.dispose();
  }
}
