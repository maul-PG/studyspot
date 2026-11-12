import 'package:flutter/material.dart';
import '../../models/spot_model.dart';
import '../../services/share_service.dart';
import '../icons/studyspot_svg_icons.dart';
import '../inputs/app_button.dart';

class _ShareSheetColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color handle = Color(0xFFCCD1CC);
  static const Color inset = Color(0xFFF8F9F7);
  static const Color borderInset = Color(0xFFE4E7E2);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class ShareSpotBottomSheet extends StatefulWidget {
  final SpotModel spot;

  const ShareSpotBottomSheet({super.key, required this.spot});

  static Future<void> show(BuildContext context, {required SpotModel spot}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ShareSpotBottomSheet(spot: spot),
    );
  }

  @override
  State<ShareSpotBottomSheet> createState() => _ShareSpotBottomSheetState();
}

class _ShareSpotBottomSheetState extends State<ShareSpotBottomSheet> {
  bool _isCopied = false;

  @override
  Widget build(BuildContext context) {
    final previewText = ShareService.formatSpotShareText(widget.spot);

    return Container(
      decoration: const BoxDecoration(
        color: _ShareSheetColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: _ShareSheetColors.handle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Bagikan Rekomendasi Tempat',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: _ShareSheetColors.textPrimary,
                ),
              ),
              InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: StudySpotSvgIcons.getIcon(AppIconType.x, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _ShareSheetColors.inset,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _ShareSheetColors.borderInset,
                width: 1.0,
              ),
            ),
            child: Text(
              previewText,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12,
                color: _ShareSheetColors.textSecondary,
                height: 1.45,
              ),
              maxLines: 7,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: AppButton(
                  text: _isCopied ? 'Tersalin!' : 'Salin Teks',
                  variant: AppButtonVariant.outlined,
                  icon: _isCopied ? AppIconType.check : AppIconType.edit2,
                  onPressed: () async {
                    await ShareService.copyToClipboard(previewText);
                    setState(() => _isCopied = true);
                    await Future.delayed(const Duration(seconds: 2));
                    if (mounted) setState(() => _isCopied = false);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AppButton(
                  text: 'Bagikan Sekarang',
                  variant: AppButtonVariant.primary,
                  icon: AppIconType.share2,
                  onPressed: () {
                    ShareService.shareSpot(widget.spot);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AppButton(
            text: 'Buka di Google Maps',
            variant: AppButtonVariant.outlined,
            icon: AppIconType.mapPin,
            onPressed: () {
              ShareService.openGoogleMaps(
                widget.spot.latitude,
                widget.spot.longitude,
              );
            },
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}
