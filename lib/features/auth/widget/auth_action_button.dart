import 'package:flutter/material.dart';

import '../../../product/animation/scale_tap_animation.dart';

class AuthActionButton extends StatelessWidget {
  const AuthActionButton({
    super.key,
    required this.title,
    required this.onPressed,
    required this.height,
    this.width,
  });

  const AuthActionButton.text({
    super.key,
    required this.title,
    required this.onPressed,
  }) : height = null,
       width = null;

  final String title;
  final VoidCallback? onPressed;
  final double? height;
  final double? width;

  @override
  Widget build(BuildContext context) {
    if (height == null) {
      return Center(
        child: ScaleTapAnimation(
          isEnabled: onPressed != null,
          child: TextButton(onPressed: onPressed, child: Text(title)),
        ),
      );
    }

    return ScaleTapAnimation(
      isEnabled: onPressed != null,
      child: SizedBox(
        height: height,
        width: width,
        child: ElevatedButton(onPressed: onPressed, child: Text(title)),
      ),
    );
  }
}
