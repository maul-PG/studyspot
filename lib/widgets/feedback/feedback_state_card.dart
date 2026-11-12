import 'package:flutter/material.dart';
import '../icons/studyspot_svg_icons.dart';
import '../inputs/app_button.dart';

enum FeedbackType { emptySearch, gpsPermissionError }

class _FeedbackColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color borderDefault = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
  static const Color redSoftBg = Color(0xFFFCE8E6);
  static const Color redBorder = Color(0xFFA62115);
  static const Color redText = Color(0xFFA62115);
  static const Color greenSoftBg = Color(0xFFE3F2E9);
  static const Color greenBorder = Color(0xFF155E38);
  static const Color greenText = Color(0xFF155E38);
}

class FeedbackStateCard extends StatelessWidget {
  final FeedbackType type;
  final VoidCallback onAction;

  const FeedbackStateCard({
    super.key,
    required this.type,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    if (type == FeedbackType.emptySearch) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 36),
        decoration: BoxDecoration(
          color: _FeedbackColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _FeedbackColors.borderDefault, width: 1.0),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: const BoxDecoration(
                color: Color(0xFFF2F4F0),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: StudySpotSvgIcons.getIcon(
                AppIconType.search,
                size: 26,
                color: _FeedbackColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Tempat Tidak Ditemukan',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: _FeedbackColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Tidak ada tempat nugas yang cocok dengan pencarian atau filter yang dipilih.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: _FeedbackColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            AppButton(
              text: 'Reset Pencarian & Filter',
              variant: AppButtonVariant.outlined,
              height: 48,
              onPressed: onAction,
            ),
          ],
        ),
      );
    }

    // gpsPermissionError
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _FeedbackColors.redSoftBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _FeedbackColors.redBorder, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StudySpotSvgIcons.getIcon(
                AppIconType.mapPin,
                size: 20,
                color: _FeedbackColors.redText,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Layanan Lokasi GPS Tidak Aktif',
                  style: TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: _FeedbackColors.redText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Aktifkan GPS dan berikan izin lokasi agar StudySpot dapat menghitung jarak terdekat dari posisi Anda.',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              color: _FeedbackColors.textSecondary,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 14),
          AppButton(
            text: 'Aktifkan Izin Lokasi',
            variant: AppButtonVariant.dangerOutlined,
            height: 48,
            onPressed: onAction,
          ),
        ],
      ),
    );
  }

  static SnackBar createSnackBar({
    required String message,
    bool isError = false,
  }) {
    final bg = isError ? _FeedbackColors.redSoftBg : _FeedbackColors.greenSoftBg;
    final border = isError ? _FeedbackColors.redBorder : _FeedbackColors.greenBorder;
    final text = isError ? _FeedbackColors.redText : _FeedbackColors.greenText;

    return SnackBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      content: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border, width: 1.0),
        ),
        child: Row(
          children: [
            StudySpotSvgIcons.getIcon(
              isError ? AppIconType.alertCircle : AppIconType.check,
              size: 18,
              color: text,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
