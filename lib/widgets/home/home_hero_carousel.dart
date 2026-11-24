import 'package:flutter/material.dart';
import '../../models/spot_model.dart';
import '../../services/api_service.dart';
import '../badges/crowd_badge.dart';
import '../icons/studyspot_svg_icons.dart';

class HomeHeroCarousel extends StatelessWidget {
  final List<SpotModel> spots;
  final ValueChanged<int> onSelectSpot;

  const HomeHeroCarousel({super.key, required this.spots, required this.onSelectSpot});

  List<SpotModel> _getTopPicks(List<SpotModel> all) {
    final studyPicks = all.where((s) {
      final cat = s.category.toLowerCase();
      final isStudy = cat.contains('kafe') || cat.contains('coworking') || cat.contains('perpustakaan');
      return isStudy && s.rating >= 4.7;
    }).toList();

    if (studyPicks.length < 3) {
      final fallback = all.where((s) => s.rating >= 4.5).toList();
      fallback.sort((a, b) => b.rating.compareTo(a.rating));
      return fallback.take(6).toList();
    }
    studyPicks.sort((a, b) => b.rating.compareTo(a.rating));
    return studyPicks.take(6).toList();
  }

  Widget _buildCardImage(SpotModel spot) {
    final imgUrl = ApiService.resolveImageUrl(spot.imageUrl.split(',').first.trim());

    return SizedBox(
      height: 90,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(color: const Color(0xFFF0F2ED)),
          Image.asset('assets/images/spots/spot_${spot.id}.webp', fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
          if (imgUrl.isNotEmpty)
            Image.network(imgUrl, fit: BoxFit.cover, gaplessPlayback: true, cacheWidth: 500, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x59000000), Colors.transparent]),
            ),
          ),
          Positioned(top: 8, left: 8, child: CrowdBadge(status: spot.crowdStatus)),
          Positioned(
            top: 8, right: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: const Color(0xCC111412), borderRadius: BorderRadius.circular(4)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, size: 11, color: Color(0xFFFFB800)),
                  const SizedBox(width: 3),
                  Text(spot.rating.toStringAsFixed(1), style: const TextStyle(fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardInfo(SpotModel spot) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(spot.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 13, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text('${spot.area} • Wi-Fi ${spot.wifiSpeed}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Inter', fontSize: 11, color: Color(0xFF525954))),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (spots.isEmpty) return const SizedBox.shrink();
    final topPicks = _getTopPicks(spots);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Rekomendasi Nugas Terbaik', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF111412))),
              Row(
                children: [
                  StudySpotSvgIcons.getIcon(AppIconType.checkCircle, size: 14, color: const Color(0xFF155E38)),
                  const SizedBox(width: 4),
                  const Text('Kondusif', style: TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF155E38))),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 152,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: topPicks.length,
            itemBuilder: (context, index) {
              final spot = topPicks[index];
              return Container(
                width: 240,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFD8DCD6))),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onSelectSpot(spot.id),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [_buildCardImage(spot), _buildCardInfo(spot)],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
