import 'package:flutter/material.dart';

class SimpleHeaderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment(0.28, 0.95),
        end: Alignment(0.45, 0.17),
        colors: [
          Color(0xFF0993AC),
          Color(0xFF165E80),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    final path = Path();
    final scaleX = size.width / 414;
    final scaleY = size.height / 218;
    path.moveTo(size.width, 0);
    path.lineTo(0, 0);
    path.lineTo(0, 118 * scaleY);
    path.cubicTo(
      0,
      (118 + 27.614) * scaleY,
      22.3858 * scaleX,
      168 * scaleY,
      50 * scaleX,
      168 * scaleY,
    );
    path.lineTo(364 * scaleX, 168 * scaleY);
    path.cubicTo(
      (364 + 27.614) * scaleX,
      168 * scaleY,
      size.width,
      (168 + 22.386) * scaleY,
      size.width,
      218 * scaleY,
    );
    path.lineTo(size.width, 0);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
