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
    return Image.asset(
      _imagePath,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        debugPrint(_imagePath);
        debugPrint(error.toString());
        return Center(
          child: Icon(
            Icons.broken_image_outlined,
            color: Theme.of(context).colorScheme.primary,
          ),
        );
      },
    );
  }

  String get _imagePath {
    return 'assets/images/profile/$name.png';
  }
}
