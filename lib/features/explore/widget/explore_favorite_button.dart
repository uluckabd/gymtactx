import 'package:flutter/material.dart';

import '../../../product/language/app_strings.dart';
import '../controller/explore_favorites_controller.dart';

class ExploreFavoriteButton extends StatelessWidget {
  const ExploreFavoriteButton({
    super.key,
    required this.isFavorite,
    required this.onTap,
  });

  final bool Function() isFavorite;
  final VoidCallback onTap;

  final AppStrings _strings = const AppStrings();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: ExploreFavoritesController.instance,
      builder: (context, child) {
        final bool isSaved = isFavorite();

        return IconButton(
          onPressed: onTap,
          tooltip: isSaved
              ? _strings.removeFromFavorites
              : _strings.addToFavorites,
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
              key: ValueKey<bool>(isSaved),
              color: theme.colorScheme.primary,
            ),
          ),
        );
      },
    );
  }
}
