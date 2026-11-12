import 'package:flutter/material.dart';
import '../icons/studyspot_svg_icons.dart';

class _SpecTagColors {
  static const Color defaultBg = Color(0xFFF8F9F7);
  static const Color defaultBorder = Color(0xFFD8DCD6);
  static const Color defaultText = Color(0xFF111412);

  static const Color nearbyBg = Color(0xFFE7F0EB);
  static const Color nearbyBorder = Color(0xFF143D2B);
  static const Color nearbyText = Color(0xFF143D2B);
}

class SpecTag extends StatelessWidget {
  final String label;
  final AppIconType? icon;
  final bool isNearbyHighlight;

  const SpecTag({
    super.key,
    required this.label,
    this.icon,
    this.isNearbyHighlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final bg = isNearbyHighlight ? _SpecTagColors.nearbyBg : _SpecTagColors.defaultBg;
    final border = isNearbyHighlight ? _SpecTagColors.nearbyBorder : _SpecTagColors.defaultBorder;
    final textColor = isNearbyHighlight ? _SpecTagColors.nearbyText : _SpecTagColors.defaultText;
    final borderWidth = isNearbyHighlight ? 1.5 : 1.0;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border, width: borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            StudySpotSvgIcons.getIcon(
              icon!,
              size: 13,
              color: textColor,
            ),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
