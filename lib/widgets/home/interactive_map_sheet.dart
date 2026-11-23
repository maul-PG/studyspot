import 'package:flutter/material.dart';
import '../../models/spot_model.dart';
import '../badges/crowd_badge.dart';
import '../icons/studyspot_svg_icons.dart';

class InteractiveMapSheet extends StatefulWidget {
  final List<SpotModel> spots;
  final ValueChanged<int> onSelectSpot;

  const InteractiveMapSheet({super.key, required this.spots, required this.onSelectSpot});

  static void show(BuildContext context, List<SpotModel> spots, ValueChanged<int> onSelect) {
    showModalBottomSheet(
      context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
      builder: (_) => InteractiveMapSheet(spots: spots, onSelectSpot: onSelect),
    );
  }

  @override
  State<InteractiveMapSheet> createState() => _InteractiveMapSheetState();
}

class _InteractiveMapSheetState extends State<InteractiveMapSheet> {
  SpotModel? _selectedSpot;

  @override
  void initState() {
    super.initState();
    if (widget.spots.isNotEmpty) _selectedSpot = widget.spots.first;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      decoration: const BoxDecoration(color: Color(0xFFF2F4F0), borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20)), border: Border(bottom: BorderSide(color: Color(0xFFD8DCD6)))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    StudySpotSvgIcons.getIcon(AppIconType.mapPin, size: 18, color: const Color(0xFF143D2B)),
                    const SizedBox(width: 8),
                    const Text('Peta Sebaran Ruang Belajar DIY', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 15, fontWeight: FontWeight.w700)),
                  ],
                ),
                InkWell(onTap: () => Navigator.pop(context), child: StudySpotSvgIcons.getIcon(AppIconType.x, size: 20)),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Container(
                  color: const Color(0xFFE8ECE5),
                  child: CustomPaint(size: Size.infinite, painter: _MapCanvasPainter()),
                ),
                Positioned.fill(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return Stack(
                        children: widget.spots.take(15).map((spot) {
                          final nx = ((spot.longitude - 110.35) / 0.12).clamp(0.08, 0.90);
                          final ny = ((-spot.latitude - 7.68) / 0.14).clamp(0.08, 0.88);
                          final isSelected = _selectedSpot?.id == spot.id;

                          return Positioned(
                            left: constraints.maxWidth * nx - 16,
                            top: constraints.maxHeight * ny - 16,
                            child: GestureDetector(
                              onTap: () => setState(() => _selectedSpot = spot),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: isSelected ? 34 : 26, height: isSelected ? 34 : 26,
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFF143D2B) : Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: const Color(0xFF143D2B), width: 2),
                                  boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 2))],
                                ),
                                alignment: Alignment.center,
                                child: StudySpotSvgIcons.getIcon(AppIconType.mapPin, size: isSelected ? 16 : 13, color: isSelected ? Colors.white : const Color(0xFF143D2B)),
                              ),
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 12, left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFFD8DCD6))),
                    child: const Text('📍 Pusat: Kampus UPN Veteran Yogyakarta', style: TextStyle(fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
          if (_selectedSpot != null)
            Container(
              padding: const EdgeInsets.all(14), color: Colors.white,
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      width: 58, height: 58,
                      child: _selectedSpot!.imageUrl.isNotEmpty
                          ? Image.network(_selectedSpot!.imageUrl, fit: BoxFit.cover, cacheWidth: 200, errorBuilder: (_, __, ___) => const SizedBox.shrink())
                          : Container(color: const Color(0xFFF2F4F0)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_selectedSpot!.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 14, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text('${_selectedSpot!.area} • Wi-Fi ${_selectedSpot!.wifiSpeed}', style: const TextStyle(fontFamily: 'Inter', fontSize: 11.5, color: Color(0xFF525954))),
                        const SizedBox(height: 4),
                        CrowdBadge(status: _selectedSpot!.crowdStatus),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      widget.onSelectSpot(_selectedSpot!.id);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF143D2B), foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    child: const Text('Detail', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 12, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _MapCanvasPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()..color = const Color(0xFFD6DDD2)..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 32) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = 0; y < size.height; y += 32) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
