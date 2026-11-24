import 'package:flutter/material.dart';
import '../icons/studyspot_svg_icons.dart';

class AreaFilterBottomSheet extends StatelessWidget {
  final String selectedArea;
  final ValueChanged<String> onAreaSelected;

  static const List<String> areaOptions = [
    'Semua', 'Condongcatur', 'Seturan & Babarsari', 'Kaliurang', 'Kota Jogja', 'Bantul'
  ];

  const AreaFilterBottomSheet({
    super.key,
    required this.selectedArea,
    required this.onAreaSelected,
  });

  static Future<void> show(BuildContext context, {required String currentArea, required ValueChanged<String> onSelected}) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (_) => AreaFilterBottomSheet(selectedArea: currentArea, onAreaSelected: onSelected),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Pilih Wilayah Tempat', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF111412))),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: StudySpotSvgIcons.getIcon(AppIconType.x, size: 18, color: const Color(0xFF525954)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...areaOptions.map((area) {
              final isSelected = selectedArea == area;
              return ListTile(
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                leading: StudySpotSvgIcons.getIcon(
                  AppIconType.mapPin,
                  size: 18,
                  color: isSelected ? const Color(0xFF143D2B) : const Color(0xFF8A918B),
                ),
                title: Text(
                  area == 'Semua' ? 'Semua Wilayah' : area,
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 14,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF143D2B) : const Color(0xFF111412),
                  ),
                ),
                trailing: isSelected
                    ? Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Color(0xFFE7F0EB), shape: BoxShape.circle),
                        child: StudySpotSvgIcons.getIcon(AppIconType.check, size: 14, color: const Color(0xFF143D2B)),
                      )
                    : null,
                onTap: () {
                  onAreaSelected(area);
                  Navigator.pop(context);
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
