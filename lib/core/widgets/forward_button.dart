// Custom painter for the forward button SVG
import 'package:flutter/material.dart';

class ForwardButtonSvgPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    // Circle background
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    canvas.drawCircle(center, radius, paint);

    // Arrow shape (mirrored from back button)
    final arrowPaint = Paint()
      ..color = const Color(0xFF0993AC)
      ..style = PaintingStyle.fill;

    final scaleX = size.width / 33.3333;
    final scaleY = size.height / 33.3333;

    // Arrow path flipped horizontally
    // Original: M16.6667 15H23.3333V18.3333H16.6667V23.3333L10 16.6667L16.6667 10V15Z
    // Mirrored version → M16.6667 15H10V18.3333H16.6667V23.3333L23.3333 16.6667L16.6667 10V15Z
    final arrowPath = Path();
    arrowPath.moveTo(16.6667 * scaleX, 15 * scaleY);
    arrowPath.lineTo(10 * scaleX, 15 * scaleY);
    arrowPath.lineTo(10 * scaleX, 18.3333 * scaleY);
    arrowPath.lineTo(16.6667 * scaleX, 18.3333 * scaleY);
    arrowPath.lineTo(16.6667 * scaleX, 23.3333 * scaleY);
    arrowPath.lineTo(23.3333 * scaleX, 16.6667 * scaleY);
    arrowPath.lineTo(16.6667 * scaleX, 10 * scaleY);
    arrowPath.close();

    canvas.drawPath(arrowPath, arrowPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// Forward button widget
class ForwardButton extends StatelessWidget {
  final VoidCallback? onPressed;
  const ForwardButton({super.key, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: CustomPaint(
        size: const Size(34, 34),
        painter: ForwardButtonSvgPainter(),
      ),
    );
  }
}
