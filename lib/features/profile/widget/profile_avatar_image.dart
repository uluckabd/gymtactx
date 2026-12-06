import 'package:flutter/material.dart';

import '../../../product/animation/image_frame_transition.dart';

class ProfileAvatarImage extends StatelessWidget {
  const ProfileAvatarImage({
    super.key,
    required this.imageUrl,
    required this.size,
    required this.placeholderIconSize,
  });

  final String? imageUrl;
  final double size;
  final double placeholderIconSize;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl?.trim();
    if (url == null || url.isEmpty) return _placeholder(context);

    return Image.network(
      url,
      fit: BoxFit.cover,
      cacheWidth: (size * MediaQuery.devicePixelRatioOf(context)).ceil(),
      frameBuilder: fadeInImageFrame,
      errorBuilder: (context, error, stackTrace) => _placeholder(context),
    );
  }

  Widget _placeholder(BuildContext context) => Icon(
    Icons.person_outline,
    size: placeholderIconSize,
    color: Theme.of(context).colorScheme.primary,
  );
}
