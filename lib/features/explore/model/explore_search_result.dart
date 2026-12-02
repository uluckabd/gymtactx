import '../../../product/language/app_strings.dart';
import 'exercise_detail.dart';
import 'fitness_article.dart';
import 'workout_template.dart';

enum ExploreSearchType { exercise, program, article }

extension ExploreSearchTypeExtension on ExploreSearchType {
  String get title {
    const strings = AppStrings();

    switch (this) {
      case ExploreSearchType.exercise:
        return strings.savedExercises;

      case ExploreSearchType.program:
        return strings.savedPrograms;

      case ExploreSearchType.article:
        return strings.savedArticles;
    }
  }
}

class ExploreSearchResult {
  const ExploreSearchResult.exercise(ExerciseDetail detail)
    : type = ExploreSearchType.exercise,
      exercise = detail,
      program = null,
      article = null;

  const ExploreSearchResult.program(WorkoutTemplate template)
    : type = ExploreSearchType.program,
      exercise = null,
      program = template,
      article = null;

  const ExploreSearchResult.article(FitnessArticle fitnessArticle)
    : type = ExploreSearchType.article,
      exercise = null,
      program = null,
      article = fitnessArticle;

  final ExploreSearchType type;

  final ExerciseDetail? exercise;
  final WorkoutTemplate? program;
  final FitnessArticle? article;

  String get title {
    switch (type) {
      case ExploreSearchType.exercise:
        return exercise!.exercise.name;

      case ExploreSearchType.program:
        return program!.title;

      case ExploreSearchType.article:
        return article!.title;
    }
  }
}
