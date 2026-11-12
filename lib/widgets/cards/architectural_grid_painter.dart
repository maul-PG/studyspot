import 'package:flutter/material.dart';

class ArchitecturalGridPainter extends CustomPainter {
  final Color lineColor;
  final double step;

  const ArchitecturalGridPainter({
    this.lineColor = const Color(0xFFE4E7E2),
    this.step = 32.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1.0;

    for (double x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
