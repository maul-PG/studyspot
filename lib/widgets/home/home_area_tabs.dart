import 'package:flutter/material.dart';

class HomeAreaTabs extends StatelessWidget {
  final String selectedArea;
  final ValueChanged<String> onAreaChanged;

  static const List<String> areas = [
    'Semua',
    'Condongcatur',
    'Seturan & Babarsari',
    'Kaliurang',
    'Kota Jogja',
    'Bantul',
  ];

  const HomeAreaTabs({
    super.key,
    required this.selectedArea,
    required this.onAreaChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: areas.map((area) {
          final isSelected = selectedArea == area;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => onAreaChanged(area),
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFFE7F0EB) : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF143D2B) : const Color(0xFFD8DCD6),
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: Text(
                  area,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF143D2B) : const Color(0xFF525954),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
