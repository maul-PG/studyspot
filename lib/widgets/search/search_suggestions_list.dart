import 'package:flutter/material.dart';
import '../../models/spot_model.dart';
import '../icons/studyspot_svg_icons.dart';

class SearchSuggestionsList extends StatelessWidget {
  final String query;
  final List<SpotModel> allSpots;
  final ValueChanged<String> onSelectSuggestion;

  static const List<String> popularAreas = [
    'Condongcatur', 'Seturan & Babarsari', 'Kaliurang', 'Kota Jogja', 'Bantul'
  ];

  const SearchSuggestionsList({
    super.key,
    required this.query,
    required this.allSpots,
    required this.onSelectSuggestion,
  });

  List<_SuggestionItem> _buildSuggestions() {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return popularAreas.map((a) => _SuggestionItem(
        title: a, subtitle: 'Area Populer Mahasiswa', icon: AppIconType.mapPin,
      )).toList();
    }

    final List<_SuggestionItem> list = [];
    for (final area in popularAreas) {
      if (area.toLowerCase().contains(q)) {
        list.add(_SuggestionItem(title: area, subtitle: 'Filter Wilayah', icon: AppIconType.mapPin));
      }
    }

    final matchedSpots = allSpots.where((s) =>
      s.name.toLowerCase().contains(q) || s.address.toLowerCase().contains(q)).take(6);
    for (final spot in matchedSpots) {
      list.add(_SuggestionItem(title: spot.name, subtitle: '${spot.category} • ${spot.area}', icon: AppIconType.search));
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final suggestions = _buildSuggestions();
    if (suggestions.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        child: Text('Tidak ada rekomendasi yang cocok.', style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: Color(0xFF525954))),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      itemCount: suggestions.length,
      separatorBuilder: (_, __) => const Divider(height: 1, color: Color(0xFFE4E7E2)),
      itemBuilder: (context, index) {
        final item = suggestions[index];
        return ListTile(
          dense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          leading: Container(
            width: 34, height: 34,
            decoration: BoxDecoration(color: const Color(0xFFE7F0EB), borderRadius: BorderRadius.circular(8)),
            child: Center(child: StudySpotSvgIcons.getIcon(item.icon, size: 16, color: const Color(0xFF143D2B))),
          ),
          title: Text(item.title, style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFF111412))),
          subtitle: Text(item.subtitle, style: const TextStyle(fontFamily: 'Inter', fontSize: 11.5, color: Color(0xFF525954))),
          trailing: StudySpotSvgIcons.getIcon(AppIconType.arrowUp, size: 14, color: const Color(0xFF8A918B)),
          onTap: () => onSelectSuggestion(item.title),
        );
      },
    );
  }
}

class _SuggestionItem {
  final String title;
  final String subtitle;
  final AppIconType icon;
  const _SuggestionItem({required this.title, required this.subtitle, required this.icon});
}
