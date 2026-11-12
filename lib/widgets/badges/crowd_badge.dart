import 'package:flutter/material.dart';

class _CrowdBadgeColors {
  static const Color sepiBg = Color(0xFFE3F2E9);
  static const Color sepiBorder = Color(0xFFA8D5BC);
  static const Color sepiText = Color(0xFF155E38);

  static const Color sedangBg = Color(0xFFFEF3E2);
  static const Color sedangBorder = Color(0xFFFCD6A1);
  static const Color sedangText = Color(0xFF8C4700);

  static const Color penuhBg = Color(0xFFFCE8E6);
  static const Color penuhBorder = Color(0xFFF7B5AF);
  static const Color penuhText = Color(0xFFA62115);

  static const Color inactiveSegment = Color(0xFFCCD1CC);
}

class CrowdBadge extends StatelessWidget {
  final String status;
  final String? customLabel;
  final bool showCapacityBar;

  const CrowdBadge({
    super.key,
    required this.status,
    this.customLabel,
    this.showCapacityBar = true,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color textAndDot;
    int activeSegments;

    switch (status.toLowerCase()) {
      case 'sedang':
        bg = _CrowdBadgeColors.sedangBg;
        border = _CrowdBadgeColors.sedangBorder;
        textAndDot = _CrowdBadgeColors.sedangText;
        activeSegments = 2;
        break;
      case 'penuh':
        bg = _CrowdBadgeColors.penuhBg;
        border = _CrowdBadgeColors.penuhBorder;
        textAndDot = _CrowdBadgeColors.penuhText;
        activeSegments = 3;
        break;
      case 'sepi':
      default:
        bg = _CrowdBadgeColors.sepiBg;
        border = _CrowdBadgeColors.sepiBorder;
        textAndDot = _CrowdBadgeColors.sepiText;
        activeSegments = 1;
        break;
    }

    final displayText = customLabel ?? status;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: border, width: 1.0),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: textAndDot,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            displayText,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textAndDot,
            ),
          ),
          if (showCapacityBar) ...[
            const SizedBox(width: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) {
                final isActive = index < activeSegments;
                return Container(
                  margin: EdgeInsets.only(right: index < 2 ? 2.0 : 0),
                  width: 7,
                  height: 3,
                  decoration: BoxDecoration(
                    color: isActive ? textAndDot : _CrowdBadgeColors.inactiveSegment,
                    borderRadius: BorderRadius.circular(1.5),
                  ),
                );
              }),
            ),
          ],
        ],
      ),
    );
  }
}
