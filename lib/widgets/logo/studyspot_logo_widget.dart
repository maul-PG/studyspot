import 'dart:math' as math;
import 'package:flutter/material.dart';

class _LogoColors {
  static const Color seedGrey = Color(0xFFCCD1CC);
  static const Color darkInk = Color(0xFF111412);
  static const Color brandGreen = Color(0xFF155E38);
  static const Color subtitleGrey = Color(0xFF8A918B);
}

enum LogoStage { seed, structure, signal, lockup }

class StudySpotLogo extends StatelessWidget {
  final LogoStage stage;
  final double size;
  final bool showText;
  final bool isHorizontal;

  const StudySpotLogo({
    super.key,
    this.stage = LogoStage.lockup,
    this.size = 56,
    this.showText = true,
    this.isHorizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    final iconWidget = CustomPaint(
      size: Size(size, size),
      painter: _StudySpotLogoPainter(stage: stage),
    );

    if (!showText && stage != LogoStage.lockup) {
      return iconWidget;
    }

    if (isHorizontal) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          iconWidget,
          const SizedBox(width: 14),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'StudySpot',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _LogoColors.darkInk,
                  letterSpacing: -0.5,
                  height: 1.1,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'CAMPUS SPACES DIRECTORY',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  color: _LogoColors.subtitleGrey,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        iconWidget,
        if (stage == LogoStage.lockup || showText) ...[
          const SizedBox(height: 14),
          const Text(
            'StudySpot',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: _LogoColors.darkInk,
              letterSpacing: -0.5,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'CAMPUS SPACES DIRECTORY',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: _LogoColors.subtitleGrey,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ],
    );
  }
}

class _StudySpotLogoPainter extends CustomPainter {
  final LogoStage stage;

  _StudySpotLogoPainter({required this.stage});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final isSeed = stage == LogoStage.seed;
    final strokeColor = isSeed ? _LogoColors.seedGrey : _LogoColors.darkInk;
    final cornerPaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.08
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final dotColor = isSeed
        ? _LogoColors.seedGrey
        : (stage == LogoStage.structure ? _LogoColors.darkInk : _LogoColors.brandGreen);
    final dotPaint = Paint()
      ..color = dotColor
      ..style = PaintingStyle.fill;

    // Corner bracket path
    final cornerPath = Path();
    final left = w * 0.22;
    final top = h * 0.22;
    final right = w * 0.78;
    final bottom = h * 0.78;
    final cornerRadius = w * 0.18;

    cornerPath.moveTo(left, bottom);
    cornerPath.lineTo(left, top + cornerRadius);
    cornerPath.arcToPoint(
      Offset(left + cornerRadius, top),
      radius: Radius.circular(cornerRadius),
    );
    cornerPath.lineTo(right, top);
    canvas.drawPath(cornerPath, cornerPaint);

    // Center focal dot
    final centerDot = Offset(w * 0.48, h * 0.48);
    canvas.drawCircle(centerDot, w * 0.07, dotPaint);

    // Signal wifi arcs
    if (stage == LogoStage.signal || stage == LogoStage.lockup) {
      final signalPaint = Paint()
        ..color = _LogoColors.brandGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = w * 0.06
        ..strokeCap = StrokeCap.round;

      // Arc 1
      final rect1 = Rect.fromCircle(center: centerDot, radius: w * 0.16);
      canvas.drawArc(rect1, -math.pi * 0.85, math.pi * 0.7, false, signalPaint);

      // Arc 2
      final rect2 = Rect.fromCircle(center: centerDot, radius: w * 0.26);
      canvas.drawArc(rect2, -math.pi * 0.85, math.pi * 0.7, false, signalPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _StudySpotLogoPainter oldDelegate) {
    return oldDelegate.stage != stage;
  }
}
