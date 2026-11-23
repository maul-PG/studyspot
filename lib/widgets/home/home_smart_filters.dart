import 'package:flutter/material.dart';
import '../icons/studyspot_svg_icons.dart';

class SmartFilterOption {
  final String keyName;
  final String label;
  final AppIconType icon;

  const SmartFilterOption({
    required this.keyName,
    required this.label,
    required this.icon,
  });
}

class HomeSmartFilters extends StatelessWidget {
  final String? activeFilter;
  final ValueChanged<String?> onFilterSelected;

  static const List<SmartFilterOption> options = [
    SmartFilterOption(keyName: 'sepi', label: 'Sepi Sekarang', icon: AppIconType.user),
    SmartFilterOption(keyName: 'colokan', label: 'Banyak Colokan', icon: AppIconType.plug),
    SmartFilterOption(keyName: 'wifi', label: 'Wi-Fi Kencang (>50Mbps)', icon: AppIconType.wifi),
    SmartFilterOption(keyName: '24jam', label: 'Buka 24 Jam', icon: AppIconType.clock),
  ];

  const HomeSmartFilters({
    super.key,
    required this.activeFilter,
    required this.onFilterSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: options.map((opt) {
          final isSelected = activeFilter == opt.keyName;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              onTap: () => onFilterSelected(isSelected ? null : opt.keyName),
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF143D2B) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF143D2B) : const Color(0xFFD8DCD6),
                    width: isSelected ? 1.5 : 1.0,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StudySpotSvgIcons.getIcon(
                      opt.icon,
                      size: 14,
                      color: isSelected ? Colors.white : const Color(0xFF111412),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      opt.label,
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected ? Colors.white : const Color(0xFF111412),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
