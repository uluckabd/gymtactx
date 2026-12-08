import 'package:flutter/material.dart';
import 'package:gymtactx/features/coach/programs/view/program_library_create_dialog.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_catalog.dart';
import 'package:gymtactx/features/exercise_catalog/data/exercise_library_category_repository.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise_library_category.dart';
import 'package:gymtactx/features/exercise_catalog/view/exercise_library_category_page.dart';
import 'package:gymtactx/features/exercise_catalog/widget/exercise_library_category_card.dart';
import 'package:gymtactx/features/program/data/training_program_template_repository.dart';
import 'package:gymtactx/features/program/model/training_program.dart';
import 'package:gymtactx/features/program/model/training_program_template.dart';
import 'package:gymtactx/features/program/view/training_program_template_detail_page.dart';
import 'package:gymtactx/features/program/widget/training_program_template_card.dart';
import 'package:gymtactx/product/constants/program_icons.dart';
import 'package:gymtactx/product/language/app_strings.dart';

class CoachProgramsPage extends StatefulWidget {
  const CoachProgramsPage({super.key});

  @override
  State<CoachProgramsPage> createState() => _CoachProgramsPageState();
}

class _CoachProgramsPageState extends State<CoachProgramsPage>
    with AutomaticKeepAliveClientMixin {
  static const _strings = AppStrings();

  static const double _padding = 16;
  static const double _spacing = 12;
  static const double _programCardHeight = 190;
  static const double _categoryCardHeight = 94;

  late final TrainingProgramTemplateRepository _programRepository;
  late final ExerciseLibraryCategoryRepository _categoryRepository;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    _programRepository = TrainingProgramTemplateRepository();
    _categoryRepository = ExerciseLibraryCategoryRepository();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      appBar: AppBar(title: Text(_strings.coachProgramsTitle)),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            _buildSectionTitle(
              _strings.readyTrainingPrograms,
              onAdd: _createProgram,
              tooltip: _strings.libraryCreateProgram,
            ),

            _buildReadyPrograms(),

            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: _padding,
                  vertical: 20,
                ),
                child: Divider(height: 1),
              ),
            ),

            _buildLibraryHeader(),

            _buildExerciseCategories(),

            SliverToBoxAdapter(child: SizedBox(height: bottomInset + _padding)),
          ],
        ),
      ),
    );
  }

  // Bölüm başlığı

  Widget _buildSectionTitle(
    String title, {
    required VoidCallback onAdd,
    required String tooltip,
  }) {
    final theme = Theme.of(context);

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _padding, vertical: 8),
        child: Row(
          children: [
            Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
            IconButton(
              onPressed: onAdd,
              tooltip: tooltip,
              icon: Icon(
                Icons.add_circle_outline,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Yatay hazır program listesi

  Widget _buildReadyPrograms() {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: _programCardHeight,
        child: ListenableBuilder(
          listenable: _programRepository,
          builder: (context, child) {
            final programs = _programRepository.templates;

            return ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: _padding),
              itemCount: programs.length,
              itemBuilder: (context, index) {
                final template = programs[index];

                return Padding(
                  key: ValueKey(template.id),
                  padding: EdgeInsets.only(
                    right: index == programs.length - 1 ? 0 : _spacing,
                  ),
                  child: TrainingProgramTemplateCard(
                    template: template,
                    icon: ProgramIcons.resolve(template.iconKey),
                    accentColor: _resolveProgramColor(
                      context,
                      template.iconKey,
                    ),
                    onTap: () => _openProgram(template),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  // Hareket kütüphanesi başlığı

  Widget _buildLibraryHeader() {
    final theme = Theme.of(context);

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(_padding, 0, _padding, _padding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _strings.exerciseLibrary,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: _createCategory,
                  tooltip: _strings.libraryCreateCategory,
                  icon: Icon(
                    Icons.add_circle_outline,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 6),

            Text(
              _strings.exerciseLibraryDescription,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  // Dinamik kategori kartları

  Widget _buildExerciseCategories() {
    return ListenableBuilder(
      listenable: _categoryRepository,
      builder: (context, child) {
        final categories = _categoryRepository.categories;

        return SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: _padding),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: _spacing,
              crossAxisSpacing: _spacing,
              mainAxisExtent: _categoryCardHeight,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];

              return ExerciseLibraryCategoryCard(
                key: ValueKey(category.id),
                category: category,
                onTap: () => _openCategory(category),
              );
            },
          ),
        );
      },
    );
  }

  // Tema uyumlu program renkleri

  Color _resolveProgramColor(BuildContext context, String iconKey) {
    final colors = Theme.of(context).colorScheme;

    switch (iconKey) {
      case 'biceps-flexed':
        return colors.secondary;

      case 'heart-pulse':
        return colors.error;

      case 'chart-no-axes-column-increasing':
        return colors.tertiary;

      default:
        return colors.primary;
    }
  }

  // Yeni hazır program oluşturma

  Future<void> _createProgram() async {
    final result = await showDialog<ProgramLibraryCreateResult>(
      context: context,
      builder: (context) {
        return const ProgramLibraryCreateDialog(isProgram: true);
      },
    );

    if (!mounted || result == null) return;

    final exists = _programRepository.templates.any(
      (template) =>
          template.name.trim().toLowerCase() ==
          result.name.trim().toLowerCase(),
    );

    if (exists) {
      _showMessage(_strings.libraryNameAlreadyExists);
      return;
    }

    final id = 'template_${DateTime.now().microsecondsSinceEpoch}';

    final template = TrainingProgramTemplate(
      id: id,
      description: result.description,
      iconKey: 'dumbbell',
      program: TrainingProgram(
        id: id,
        name: result.name,
        trainerName: _strings.templateTrainerName,
        durationWeeks: result.durationWeeks,
        exercises: const [],
      ),
    );

    await _openProgram(template, isNew: true);
  }

  // Program detay ve düzenleme ekranı

  Future<void> _openProgram(
    TrainingProgramTemplate template, {
    bool isNew = false,
  }) async {
    final result = await Navigator.of(context).push<TrainingProgramTemplate>(
      MaterialPageRoute<TrainingProgramTemplate>(
        builder: (context) {
          return TrainingProgramTemplateDetailPage(template: template);
        },
      ),
    );

    if (!mounted || result == null) return;

    final isSaved = isNew
        ? _programRepository.addTemplate(result)
        : _programRepository.updateTemplate(result);

    _showMessage(
      !isSaved
          ? _strings.programSaveError
          : isNew
          ? _strings.programCreateSuccess
          : _strings.programUpdateSuccess,
    );
  }

  // Yeni hareket kategorisi oluşturma

  Future<void> _createCategory() async {
    final result = await showDialog<ProgramLibraryCreateResult>(
      context: context,
      builder: (context) {
        return const ProgramLibraryCreateDialog(isProgram: false);
      },
    );

    if (!mounted || result == null) return;

    final exists = _categoryRepository.categories.any(
      (category) =>
          category.title.trim().toLowerCase() ==
          result.name.trim().toLowerCase(),
    );

    if (exists) {
      _showMessage(_strings.libraryNameAlreadyExists);
      return;
    }

    final category = ExerciseLibraryCategory(
      id: 'category_${DateTime.now().microsecondsSinceEpoch}',
      title: result.name,
      iconKey: 'dumbbell',
    );

    final isSaved = _categoryRepository.addCategory(category);

    _showMessage(
      isSaved
          ? _strings.libraryCategoryAdded
          : _strings.libraryCategorySaveError,
    );
  }

  // Kategori detay ekranı

  void _openCategory(ExerciseLibraryCategory category) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => ExerciseLibraryCategoryPage(
          category: category,
          catalog: ExerciseCatalog.shared,
          categoryRepository: _categoryRepository,
        ),
      ),
    );
  }

  // Ortak bildirim metodu

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // Kaynakları temizleme

  @override
  void dispose() {
    _programRepository.dispose();
    _categoryRepository.dispose();

    super.dispose();
  }
}
