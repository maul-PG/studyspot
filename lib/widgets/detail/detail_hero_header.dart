import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../badges/crowd_badge.dart';
import '../cards/architectural_grid_painter.dart';

class DetailHeroHeader extends StatelessWidget {
  final int? spotId;
  final String crowdStatus;
  final String? imageUrl;

  const DetailHeroHeader({
    super.key,
    this.spotId,
    required this.crowdStatus,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 190,
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAF8),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFD8DCD6)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: ArchitecturalGridPainter()),
          if (spotId != null)
            Image.asset(
              'assets/images/spots/spot_$spotId.webp',
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          if (imageUrl != null && imageUrl!.isNotEmpty)
            Image.network(
              ApiService.resolveImageUrl(imageUrl!.split(',').first.trim()),
              fit: BoxFit.cover,
              cacheWidth: 800,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0x66000000), Colors.transparent, Color(0x4D000000)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Align(
              alignment: Alignment.topLeft,
              child: CrowdBadge(
                status: crowdStatus,
                customLabel: 'Status Kapasitas: $crowdStatus',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
