import 'package:flutter/material.dart';

class PurpleTailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.centerRight,
        end: Alignment.centerLeft,
        colors: [
          Colors.white,
          Color(0xFFD0D0F3),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path();
    final scaleX = size.width / 414;
    final scaleY = size.height / 135;
    path.moveTo(414 * scaleX, 0);
    path.lineTo(0, 0);
    path.lineTo(0, 35 * scaleY);
    path.cubicTo(
      5.18697e-06,
      (35 + 27.614) * scaleY,
      22.3858 * scaleX,
      85 * scaleY,
      50 * scaleX,
      85 * scaleY,
    );
    path.lineTo(364 * scaleX, 85 * scaleY);
    path.cubicTo(
      (364 + 27.614) * scaleX,
      85 * scaleY,
      414 * scaleX,
      (85 + 22.386) * scaleY,
      414 * scaleX,
      135 * scaleY,
    );
    path.lineTo(414 * scaleX, 0);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
