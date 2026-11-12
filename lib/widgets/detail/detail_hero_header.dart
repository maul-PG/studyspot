import 'package:flutter/material.dart';
import '../badges/crowd_badge.dart';
import '../cards/architectural_grid_painter.dart';

class _HeroColors {
  static const Color gridBg = Color(0xFFF9FAF8);
  static const Color border = Color(0xFFD8DCD6);
}

class DetailHeroHeader extends StatelessWidget {
  final String crowdStatus;

  const DetailHeroHeader({super.key, required this.crowdStatus});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: _HeroColors.gridBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _HeroColors.border),
      ),
      child: CustomPaint(
        painter: const ArchitecturalGridPainter(),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Align(
            alignment: Alignment.topLeft,
            child: CrowdBadge(
              status: crowdStatus,
              customLabel: 'Status: $crowdStatus (<30% Terisi)',
            ),
          ),
        ),
      ),
    );
  }
}
