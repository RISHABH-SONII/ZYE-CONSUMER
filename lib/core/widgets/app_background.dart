import 'package:flutter/material.dart';
import 'package:zye/core/constants/app_images.dart';

class AppBackground extends StatelessWidget {
  final Widget child;
  final BoxFit fit;
  final double opacity;

  const AppBackground({
    super.key,
    required this.child,
    this.fit = BoxFit.cover,
    this.opacity = 1.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppImages.appBackground),
          fit: BoxFit.cover,
        ),
      ),
      child: child,
    );
  }
}
