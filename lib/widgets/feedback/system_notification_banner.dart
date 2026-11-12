import 'package:flutter/material.dart';
import '../icons/studyspot_svg_icons.dart';

enum BannerNotificationType { immediateCrowd, scheduledReminder }

class _BannerColors {
  static const Color bannerBg = Color(0xFF143D2B);
  static const Color bannerBorder = Color(0xFF143D2B);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFFCCD1CC);
  static const Color greenIconBg = Color(0xFFE7F0EB);
  static const Color greenIcon = Color(0xFF143D2B);
  static const Color amberIconBg = Color(0xFFFEF3E2);
  static const Color amberIcon = Color(0xFF8C4700);
}

class SystemNotificationBanner extends StatelessWidget {
  final BannerNotificationType type;
  final String title;
  final String body;
  final VoidCallback? onDismiss;

  const SystemNotificationBanner({
    super.key,
    required this.type,
    required this.title,
    required this.body,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final bool isCrowd = type == BannerNotificationType.immediateCrowd;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _BannerColors.bannerBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _BannerColors.bannerBorder, width: 1.0),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: isCrowd
                  ? _BannerColors.greenIconBg
                  : _BannerColors.amberIconBg,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: StudySpotSvgIcons.getIcon(
              isCrowd ? AppIconType.bell : AppIconType.clock,
              size: 20,
              color: isCrowd ? _BannerColors.greenIcon : _BannerColors.amberIcon,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: _BannerColors.textWhite,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: _BannerColors.textMuted,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (onDismiss != null) ...[
            const SizedBox(width: 6),
            InkWell(
              onTap: onDismiss,
              child: StudySpotSvgIcons.getIcon(
                AppIconType.x,
                size: 16,
                color: _BannerColors.textMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
