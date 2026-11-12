import 'package:flutter/material.dart';
import '../icons/studyspot_svg_icons.dart';

class _DockColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color borderTop = Color(0xFFD8DCD6);
  static const Color active = Color(0xFF111412);
  static const Color inactive = Color(0xFF525954);
  static const Color indicatorBar = Color(0xFFCCD1CC);
}

class BottomNavigationDock extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const BottomNavigationDock({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 84,
      decoration: const BoxDecoration(
        color: _DockColors.surface,
        border: Border(
          top: BorderSide(color: _DockColors.borderTop, width: 1.0),
        ),
      ),
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTabItem(0, 'Beranda', AppIconType.home),
              _buildTabItem(1, 'Terdekat', AppIconType.compass),
              _buildTabItem(2, 'Favorit', AppIconType.bookmark),
              _buildTabItem(3, 'Profil', AppIconType.user),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: 134,
            height: 4,
            decoration: BoxDecoration(
              color: _DockColors.indicatorBar,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabItem(int index, String label, AppIconType icon) {
    final bool isActive = currentIndex == index;
    final color = isActive ? _DockColors.active : _DockColors.inactive;

    return InkWell(
      onTap: () => onTabSelected(index),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        constraints: const BoxConstraints(minWidth: 64, minHeight: 44),
        alignment: Alignment.center,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            StudySpotSvgIcons.getIcon(
              icon,
              size: 22,
              color: color,
              strokeWidth: isActive ? 2.0 : 1.75,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
