import 'package:flutter/material.dart';
import 'package:gymtactx/product/language/app_strings.dart';
import 'package:gymtactx/product/animation/app_animation_duration.dart';

class AppImageViewer extends StatelessWidget {
  const AppImageViewer({super.key, required this.title, this.imageProvider});

  static const _strings = AppStrings();

  final String title;
  final ImageProvider? imageProvider;

  static Future<void> show(
    BuildContext context, {
    required String title,
    ImageProvider? imageProvider,
  }) async {
    await showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.black54,
      transitionDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : AppAnimationDuration.cardEntrance,
      pageBuilder: (context, animation, secondaryAnimation) {
        return AppImageViewer(title: title, imageProvider: imageProvider);
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.94, end: 1).animate(animation),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(context),

            const SizedBox(height: 16),

            _buildImage(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(child: Text(title, style: theme.textTheme.titleMedium)),

        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }

  Widget _buildImage(BuildContext context) {
    final provider = imageProvider;

    if (provider == null) {
      return _buildPlaceholder(context, message: _strings.imageNotAvailable);
    }

    return AspectRatio(
      aspectRatio: 1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: InteractiveViewer(
          minScale: 1,
          maxScale: 4,
          child: Image(
            image: provider,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return _buildPlaceholder(
                context,
                message: _strings.imageLoadError,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder(BuildContext context, {required String message}) {
    final theme = Theme.of(context);

    return AspectRatio(
      aspectRatio: 1,
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_not_supported_outlined,
              size: 48,
              color: theme.colorScheme.onSurfaceVariant,
            ),

            const SizedBox(height: 12),

            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
