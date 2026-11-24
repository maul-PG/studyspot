import 'package:flutter/material.dart';
import '../../models/spot_model.dart';
import '../icons/studyspot_svg_icons.dart';
import 'interactive_map_sheet.dart';
import 'random_spot_dialog.dart';

class HomeActionRow extends StatelessWidget {
  final List<SpotModel> spots;
  final ValueChanged<int> onSelectSpot;

  const HomeActionRow({
    super.key,
    required this.spots,
    required this.onSelectSpot,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => RandomSpotDialog.show(context, spots, onSelectSpot),
              icon: StudySpotSvgIcons.getIcon(AppIconType.compass, size: 16, color: const Color(0xFF143D2B)),
              label: const Text(
                'Pilihkan Tempat',
                style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF143D2B)),
              ),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFF143D2B)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: () => InteractiveMapSheet.show(context, spots, onSelectSpot),
            icon: StudySpotSvgIcons.getIcon(AppIconType.mapPin, size: 16, color: const Color(0xFF111412)),
            label: const Text(
              'Peta',
              style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF111412)),
            ),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(color: Color(0xFFD8DCD6)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }
}
