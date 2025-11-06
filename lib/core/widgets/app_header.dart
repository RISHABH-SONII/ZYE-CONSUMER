import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:zye/core/constants/app_images.dart';
import 'package:zye/core/constants/app_strings.dart';
import '../helpers/responsive_fonts.dart';

class AppHeader extends StatelessWidget {
  final Widget? child;
  final double height;

  const AppHeader({
    super.key,
    this.child,
    this.height = 218,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: HeaderPainter(),
        child: child,
      ),
    );
  }
}

class HeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin:
            Alignment(117 / 414, 207 / 218), // Normalized coordinates from SVG
        end: Alignment(185 / 414, 38 / 218),
        colors: [
          Color(0xFF0993AC), // #0993AC
          Color(0xFF165E80), // #165E80
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();

    // Scale the SVG path to fit the current size
    final scaleX = size.width / 414;
    final scaleY = size.height / 218;

    // Start from top-left
    path.moveTo(0, 0);

    // Line to top-right
    path.lineTo(size.width, 0);

    // Line down to start of curve
    path.lineTo(size.width, 218 * scaleY);

    // Curve section - using quadratic bezier to approximate the rounded corner
    path.lineTo(364 * scaleX, 168 * scaleY);

    // Add rounded corner (approximate)
    path.quadraticBezierTo(
      364 * scaleX, 168 * scaleY,
      (364 - 27) * scaleX, 168 * scaleY, // Control point
    );

    path.lineTo(50 * scaleX, 168 * scaleY);

    // Add rounded corner for left side
    path.quadraticBezierTo(
      22 * scaleX, 168 * scaleY,
      0, (168 - 28) * scaleY, // Control point
    );

    // Line up to starting point
    path.lineTo(0, 118 * scaleY);
    path.lineTo(0, 0);

    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Alternative simpler version that closely matches your SVG
class SimpleAppHeader extends StatelessWidget {
  final Widget? child;
  final double height;
  final bool showBackButton;
  final VoidCallback? onBackPressed;

  const SimpleAppHeader({
    super.key,
    this.child,
    this.height = 218,
    this.showBackButton = true,
    this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height + 40, // Add extra height for the purple tail
      child: Stack(
        children: [
          // Purple gradient tail positioned behind
          Positioned(
            bottom: 26, // Align at the bottom
            left: 0,
            right: 0,
            child: SizedBox(
              height: 135, // Height from SVG
              child: CustomPaint(
                painter: PurpleTailPainter(),
              ),
            ),
          ),
          // Blue header container on top
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(
              height: height,
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  bottomRight: Radius.circular(40),
                ),
              ),
              child: ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(40),
                  // bottomRight: Radius.circular(40),
                ),
                child: CustomPaint(
                  painter: SimpleHeaderPainter(),
                  child: Stack(
                    children: [
                      // Position logo and back button at the top
                      Positioned(
                        top: MediaQuery.of(context).padding.top +
                            8, // Account for status bar + small padding
                        left: 16,
                        right: 16,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // Back button
                            if (showBackButton)
                              GestureDetector(
                                onTap: onBackPressed ?? () => context.pop(),
                                child: CustomPaint(
                                  size: const Size(34, 34),
                                  painter: BackButtonSvgPainter(),
                                ),
                              )
                            else
                              const SizedBox(
                                  width: 34), // Spacer when no back button

                            // ZYE Logo and Text
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                SizedBox(
                                  width: 43,
                                  height: 43,
                                  child: Image.asset(
                                    AppImages.zyeLogoWhite,
                                    // Update with your actual logo filename
                                    width: 43,
                                    height: 43,
                                    fit: BoxFit.contain,
                                    errorBuilder: (context, error, stackTrace) {
                                      // Fallback to text logo if image not found
                                      return Container(
                                        width: 43,
                                        height: 43,
                                        alignment: Alignment.center,
                                        child: Text(
                                          AppStrings.appName,
                                          style: ResponsiveFonts.whiteText(
                                            context,
                                            ResponsiveFonts.titleLarge(context),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                                const SizedBox(
                                    width:
                                        0), // Small spacing between logo and text
                                Text(
                                  AppStrings.appName,
                                  style: ResponsiveFonts.whiteText(
                                    context,
                                    ResponsiveFonts.titleLarge(context),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// New painter for the purple tail using your SVG
class PurpleTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerRight, // x1="414" to x2="0"
        end: Alignment.centerLeft,
        colors: [
          Colors.white,
          Color(0xFFD0D0F3), // #D0D0F3
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();

    // Scale factors for responsive design
    final scaleX = size.width / 414;
    final scaleY = size.height / 140;

    // Create the exact path from your SVG
    path.moveTo(414 * scaleX, 0); // Start at top-right (414, 0)
    path.lineTo(0, 0); // Line to top-left (0, 0)
    path.lineTo(0, 35 * scaleY); // Line down to (0, 35)

    // Curved section using your SVG path
    path.cubicTo(
      5.18697e-06, (35 + 27.614) * scaleY, // Control point 1
      22.3858 * scaleX, 85 * scaleY, // Control point 2
      50 * scaleX, 85 * scaleY, // End point (50, 85)
    );

    path.lineTo(364 * scaleX, 85 * scaleY); // Line to (364, 85)

    path.cubicTo(
      (364 + 27.614) * scaleX, 85 * scaleY, // Control point 1
      414 * scaleX, (85 + 22.386) * scaleY, // Control point 2
      414 * scaleX, 135 * scaleY, // End point (414, 135)
    );

    path.lineTo(414 * scaleX, 0); // Line back to start
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SimpleHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment(0.28, 0.95), // Approximate from SVG coordinates
        end: Alignment(0.45, 0.17),
        colors: [
          Color(0xFF0993AC), // #0993AC
          Color(0xFF165E80), // #165E80
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();

    // Scale factors
    final scaleX = size.width / 414;
    final scaleY = size.height / 218;

    // Create the exact path from your SVG
    path.moveTo(size.width, 0); // Start at top-right (414, 0)
    path.lineTo(0, 0); // Line to top-left (0, 0)
    path.lineTo(0, 118 * scaleY); // Line down to (0, 118)

    // This creates the curved bottom section
    path.cubicTo(
      0, (118 + 27.614) * scaleY, // Control point 1
      22.3858 * scaleX, 168 * scaleY, // Control point 2
      50 * scaleX, 168 * scaleY, // End point (50, 168)
    );

    path.lineTo(364 * scaleX, 168 * scaleY); // Line to (364, 168)

    path.cubicTo(
      (364 + 27.614) * scaleX, 168 * scaleY, // Control point 1
      size.width, (168 + 22.386) * scaleY, // Control point 2
      size.width, 218 * scaleY, // End point (414, 218)
    );

    path.lineTo(size.width, 0); // Line back to start
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Custom painter for the back button SVG
class BackButtonSvgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Scale factors for responsive design
    final scaleX = size.width / 33.3333;
    final scaleY = size.height / 33.3333;

    // Create the exact path from your SVG
    // First, create the circle background
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw circle background
    canvas.drawCircle(center, radius, paint);

    // Now create the arrow shape
    final arrowPaint = Paint()
      ..color =
          const Color(0xFF0993AC) // Use the blue color to make arrow visible
      ..style = PaintingStyle.fill;

    final arrowPath = Path();

    // Arrow path scaled to fit the circle
    // M16.6667 15H23.3333V18.3333H16.6667V23.3333L10 16.6667L16.6667 10V15Z
    arrowPath.moveTo(16.6667 * scaleX, 15 * scaleY);
    arrowPath.lineTo(23.3333 * scaleX, 15 * scaleY);
    arrowPath.lineTo(23.3333 * scaleX, 18.3333 * scaleY);
    arrowPath.lineTo(16.6667 * scaleX, 18.3333 * scaleY);
    arrowPath.lineTo(16.6667 * scaleX, 23.3333 * scaleY);
    arrowPath.lineTo(10 * scaleX, 16.6667 * scaleY);
    arrowPath.lineTo(16.6667 * scaleX, 10 * scaleY);
    arrowPath.close();

    // Draw the arrow
    canvas.drawPath(arrowPath, arrowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
