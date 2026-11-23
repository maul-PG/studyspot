import 'dart:math';
import 'package:flutter/material.dart';
import '../../models/spot_model.dart';
import '../badges/crowd_badge.dart';
import '../icons/studyspot_svg_icons.dart';
import '../inputs/app_button.dart';

class RandomSpotDialog extends StatelessWidget {
  final SpotModel spot;
  final VoidCallback onOpenDetail;

  const RandomSpotDialog({
    super.key,
    required this.spot,
    required this.onOpenDetail,
  });

  static void show(BuildContext context, List<SpotModel> spots, ValueChanged<int> onSelect) {
    if (spots.isEmpty) return;
    final quietSpots = spots.where((s) => s.crowdStatus.toLowerCase() == 'sepi').toList();
    final candidatePool = quietSpots.isNotEmpty ? quietSpots : spots;
    final randomSpot = candidatePool[Random().nextInt(candidatePool.length)];

    showDialog(
      context: context,
      builder: (ctx) => RandomSpotDialog(
        spot: randomSpot,
        onOpenDetail: () {
          Navigator.pop(ctx);
          onSelect(randomSpot.id);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Color(0x1F000000), blurRadius: 16, offset: Offset(0, 6)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(color: const Color(0xFFE7F0EB), borderRadius: BorderRadius.circular(8)),
                  alignment: Alignment.center,
                  child: StudySpotSvgIcons.getIcon(AppIconType.compass, size: 20, color: const Color(0xFF143D2B)),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Rekomendasi Terpilih Untukmu',
                    style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
                InkWell(onTap: () => Navigator.pop(context), child: StudySpotSvgIcons.getIcon(AppIconType.x, size: 18)),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 120,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: const Color(0xFFF2F4F0)),
                    if (spot.imageUrl.isNotEmpty)
                      Image.network(spot.imageUrl, fit: BoxFit.cover, cacheWidth: 500, errorBuilder: (_, __, ___) => const SizedBox.shrink()),
                    Positioned(top: 8, left: 8, child: CrowdBadge(status: spot.crowdStatus)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(spot.name, style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 2),
            Text('${spot.category} • ${spot.area}', style: const TextStyle(fontFamily: 'Inter', fontSize: 12, color: Color(0xFF525954))),
            const SizedBox(height: 4),
            Text('Wi-Fi ${spot.wifiSpeed} • ${spot.powerOutlets}', style: const TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w500)),
            const SizedBox(height: 16),
            AppButton(text: 'Lihat Rincian Tempat', onPressed: onOpenDetail),
          ],
        ),
      ),
    );
  }
}
