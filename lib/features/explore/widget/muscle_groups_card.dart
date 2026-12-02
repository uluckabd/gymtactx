import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../../program/model/exercise.dart';

class MuscleGroupsCard extends StatelessWidget {
  const MuscleGroupsCard({
    super.key,
    required this.onMuscleGroupSelected,
    required this.onSeeAllTap,
    this.imagePaths = const {},
  });

  final ValueChanged<MuscleGroup> onMuscleGroupSelected;
  final VoidCallback onSeeAllTap;

  final Map<MuscleGroup, String> imagePaths;

  final AppStrings _strings = const AppStrings();

  final double _itemSpacing = 10;

  static const List<MuscleGroup> _muscleGroups = [
    MuscleGroup.chest,
    MuscleGroup.back,
    MuscleGroup.leg,
    MuscleGroup.shoulder,
    MuscleGroup.biceps,
    MuscleGroup.triceps,
    MuscleGroup.forearm,
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(context),
        const SizedBox(height: 12),
        _buildMuscleGroupsGrid(),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            _strings.muscleGroups,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        TextButton(onPressed: onSeeAllTap, child: Text(_strings.seeAll)),
      ],
    );
  }

  Widget _buildMuscleGroupsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      primary: false,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: _itemSpacing,
        mainAxisSpacing: _itemSpacing,
        mainAxisExtent: 126,
      ),
      itemCount: _muscleGroups.length,
      itemBuilder: (context, index) {
        final MuscleGroup muscleGroup = _muscleGroups[index];

        return _MuscleGroupItem(
          muscleGroup: muscleGroup,
          imagePath: imagePaths[muscleGroup],
          onTap: () => onMuscleGroupSelected(muscleGroup),
        );
      },
    );
  }
}

class _MuscleGroupItem extends StatelessWidget {
  const _MuscleGroupItem({
    required this.muscleGroup,
    required this.onTap,
    this.imagePath,
  });

  final MuscleGroup muscleGroup;
  final VoidCallback onTap;
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderRadius = BorderRadius.circular(14);

    return Material(
      color: Colors.transparent,
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: borderRadius,
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Column(
            children: [
              Expanded(child: _buildMuscleImage(context)),
              _buildMuscleName(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMuscleImage(BuildContext context) {
    final String? path = imagePath;

    if (path == null || path.isEmpty) {
      return _buildPlaceholder(context);
    }

    return Image.asset(
      path,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _buildPlaceholder(context);
      },
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.10),
            theme.colorScheme.surface,
          ],
        ),
      ),
      child: Center(
        child: Icon(_muscleIcon, size: 38, color: theme.colorScheme.primary),
      ),
    );
  }

  Widget _buildMuscleName(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Text(
        muscleGroup.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  IconData get _muscleIcon {
    switch (muscleGroup) {
      case MuscleGroup.chest:
        return Icons.accessibility_new_rounded;

      case MuscleGroup.back:
        return Icons.accessibility_rounded;

      case MuscleGroup.leg:
        return Icons.directions_walk_rounded;

      case MuscleGroup.shoulder:
        return Icons.sports_gymnastics_rounded;

      case MuscleGroup.biceps:
        return Icons.fitness_center_rounded;

      case MuscleGroup.triceps:
        return Icons.fitness_center_outlined;

      case MuscleGroup.forearm:
        return Icons.back_hand_outlined;
    }
  }
}
