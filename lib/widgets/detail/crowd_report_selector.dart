import 'package:flutter/material.dart';
import '../icons/studyspot_svg_icons.dart';

class _CrowdSelectorColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
  static const Color sepiActiveBg = Color(0xFFE7F0EB);
  static const Color sepiBorder = Color(0xFF143D2B);
  static const Color sedangActiveBg = Color(0xFFFEF3E2);
  static const Color sedangBorder = Color(0xFF8C4700);
  static const Color penuhActiveBg = Color(0xFFFCE8E6);
  static const Color penuhBorder = Color(0xFFA62115);
  static const Color retestBg = Color(0xFFE7F0EB);
  static const Color retestColor = Color(0xFF143D2B);
}

class CrowdReportSelector extends StatelessWidget {
  final String currentStatus;
  final ValueChanged<String> onStatusSelected;
  final VoidCallback onRetestWifiSpeed;
  final bool isRetestingSpeed;

  const CrowdReportSelector({
    super.key,
    required this.currentStatus,
    required this.onStatusSelected,
    required this.onRetestWifiSpeed,
    this.isRetestingSpeed = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _CrowdSelectorColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _CrowdSelectorColors.border, width: 1.0),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Update Status Keramaian Real-Time',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: _CrowdSelectorColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Sedang di lokasi? Perbarui status keramaian saat ini:',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              color: _CrowdSelectorColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildSegment('Sepi', const Color(0xFF155E38))),
              const SizedBox(width: 8),
              Expanded(child: _buildSegment('Sedang', const Color(0xFF8C4700))),
              const SizedBox(width: 8),
              Expanded(child: _buildSegment('Penuh', const Color(0xFFA62115))),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: isRetestingSpeed ? null : onRetestWifiSpeed,
            borderRadius: BorderRadius.circular(8),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: _CrowdSelectorColors.retestBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _CrowdSelectorColors.retestColor, width: 1.0),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isRetestingSpeed)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else
                    StudySpotSvgIcons.getIcon(AppIconType.wifi, size: 16, color: _CrowdSelectorColors.retestColor),
                  const SizedBox(width: 8),
                  Text(
                    isRetestingSpeed ? 'Mengukur Wi-Fi...' : 'Uji Ulang Speed Wi-Fi di Lokasi (Radius < 150m)',
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: _CrowdSelectorColors.retestColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegment(String status, Color color) {
    final bool isSelected = currentStatus.toLowerCase() == status.toLowerCase();

    Color bg = _CrowdSelectorColors.surface;
    Color border = _CrowdSelectorColors.border;
    double width = 1.0;

    if (isSelected) {
      if (status == 'Sepi') {
        bg = _CrowdSelectorColors.sepiActiveBg;
        border = _CrowdSelectorColors.sepiBorder;
      } else if (status == 'Sedang') {
        bg = _CrowdSelectorColors.sedangActiveBg;
        border = _CrowdSelectorColors.sedangBorder;
      } else {
        bg = _CrowdSelectorColors.penuhActiveBg;
        border = _CrowdSelectorColors.penuhBorder;
      }
      width = 1.5;
    }

    return InkWell(
      onTap: () => onStatusSelected(status),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border, width: width),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              status,
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
