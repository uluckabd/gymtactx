import 'package:flutter/material.dart';
import 'package:gymtactx/features/exercise_catalog/model/exercise_library_category.dart';
import 'package:gymtactx/product/constants/program_icons.dart';

class ExerciseLibraryCategoryCard extends StatelessWidget {
  const ExerciseLibraryCategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  final ExerciseLibraryCategory category;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                ProgramIcons.resolve(category.iconKey),
                size: 28,
                color: theme.colorScheme.primary,
              ),

              const SizedBox(height: 8),

              Text(
                category.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
