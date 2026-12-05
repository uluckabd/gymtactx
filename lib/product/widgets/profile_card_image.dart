import 'package:flutter/material.dart';

class ProfileCardImage extends StatelessWidget {
  const ProfileCardImage({
    super.key,
    required this.name,
    this.fit = BoxFit.cover,
  });

  final String name;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final double pixelRatio = MediaQuery.devicePixelRatioOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final int? cacheWidth =
            constraints.hasBoundedWidth && constraints.maxWidth > 0
            ? (constraints.maxWidth * pixelRatio).ceil()
            : null;

        return Image.asset(
          _imagePath,
          fit: fit,
          cacheWidth: cacheWidth,
          errorBuilder: (context, error, stackTrace) {
            return Center(
              child: Icon(
                Icons.broken_image_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
            );
          },
        );
      },
    );
  }

  String get _imagePath {
    return 'assets/images/profile/$name.png';
  }
}
