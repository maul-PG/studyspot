import 'package:flutter/material.dart';
import '../../models/spot_model.dart';
import '../../services/share_service.dart';
import '../feedback/feedback_state_card.dart';
import '../icons/studyspot_svg_icons.dart';
import '../inputs/app_button.dart';

class _ShareColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color handle = Color(0xFFCCD1CC);
  static const Color border = Color(0xFFD8DCD6);
  static const Color tagBg = Color(0xFFE7F0EB);
  static const Color tagBorder = Color(0x4D143D2B);
  static const Color brandGreen = Color(0xFF143D2B);
  static const Color waGreen = Color(0xFF155E38);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class ShareSpotBottomSheet extends StatelessWidget {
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

  void _handleCopy(BuildContext context) async {
    await ShareService.copyToClipboard(ShareService.formatSpotShareText(spot));
    if (!context.mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      FeedbackStateCard.createSnackBar(message: 'Tautan Google Maps & info tempat siap dibagikan.'),
    );
  }

  void _handleShare(BuildContext context) async {
    Navigator.pop(context);
    await ShareService.shareSpot(spot);
  }

  @override
  Widget build(BuildContext context) {
    final crowdPct = spot.crowdStatus == 'Sepi' ? '(<30%)' : (spot.crowdStatus == 'Sedang' ? '(30-70%)' : '(>70%)');
    final mapUrl = 'maps.google.com/?q=${spot.latitude},${spot.longitude}';

    return Container(
      decoration: const BoxDecoration(color: _ShareColors.surface, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(child: Container(width: 36, height: 4, decoration: BoxDecoration(color: _ShareColors.handle, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Bagikan Informasi Tempat', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16.5, fontWeight: FontWeight.w700, color: _ShareColors.textPrimary)),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(16),
                  child: Padding(padding: const EdgeInsets.all(4), child: StudySpotSvgIcons.getIcon(AppIconType.x, size: 20, color: _ShareColors.textPrimary)),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text('Pratinjau pesan dan titik koordinat yang akan dikirimkan ke rekan mahasiswa:', style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: _ShareColors.textSecondary)),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: _ShareColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: _ShareColors.border)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('[StudySpot Yogyakarta – Info Ruang Nugas]', style: TextStyle(fontFamily: 'RobotoMono', fontSize: 10.5, color: _ShareColors.textSecondary)),
                  const SizedBox(height: 4),
                  Text('${spot.name} (${spot.category})', style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 14.5, fontWeight: FontWeight.w700, color: _ShareColors.textPrimary)),
                  const SizedBox(height: 2),
                  Text(spot.address, style: const TextStyle(fontFamily: 'Inter', fontSize: 12, color: _ShareColors.textSecondary)),
                  const SizedBox(height: 8),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Kondisi: ${spot.crowdStatus} $crowdPct', style: const TextStyle(fontFamily: 'Inter', fontSize: 11.5, color: _ShareColors.textPrimary)),
                    Text('Wi-Fi: ${spot.wifiSpeed}', style: const TextStyle(fontFamily: 'Inter', fontSize: 11.5, color: _ShareColors.textPrimary)),
                  ]),
                  const SizedBox(height: 3),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Text('Stopkontak: ${spot.powerOutlets}', style: const TextStyle(fontFamily: 'Inter', fontSize: 11.5, color: _ShareColors.textPrimary)),
                    Text('Jam: ${spot.openingHours}', style: const TextStyle(fontFamily: 'Inter', fontSize: 11.5, color: _ShareColors.textPrimary)),
                  ]),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: _ShareColors.tagBg, borderRadius: BorderRadius.circular(6), border: Border.all(color: _ShareColors.tagBorder)),
                    child: Row(
                      children: [
                        const Icon(Icons.open_in_new, size: 14, color: _ShareColors.brandGreen),
                        const SizedBox(width: 6),
                        Expanded(child: Text(mapUrl, style: const TextStyle(fontFamily: 'RobotoMono', fontSize: 11, color: _ShareColors.brandGreen, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildAppShareBtn(context, StudySpotSvgIcons.getIcon(AppIconType.whatsapp, size: 22, color: _ShareColors.waGreen), 'WhatsApp', () => _handleShare(context)),
                _buildAppShareBtn(context, StudySpotSvgIcons.getIcon(AppIconType.telegram, size: 22, color: _ShareColors.textPrimary), 'Telegram', () => _handleShare(context)),
                _buildAppShareBtn(context, StudySpotSvgIcons.getIcon(AppIconType.copy, size: 20, color: _ShareColors.textPrimary), 'Salin Info', () => _handleCopy(context)),
                _buildAppShareBtn(context, StudySpotSvgIcons.getIcon(AppIconType.share2, size: 20, color: _ShareColors.textPrimary), 'Lainnya', () => _handleShare(context)),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Salin Teks',
                    variant: AppButtonVariant.outlined,
                    icon: AppIconType.copy,
                    onPressed: () => _handleCopy(context),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppButton(
                    text: 'Bagikan Sekarang',
                    icon: AppIconType.share2,
                    onPressed: () => _handleShare(context),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Widget _buildAppShareBtn(BuildContext context, Widget iconWidget, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Column(
        children: [
          Container(
            width: 54, height: 50,
            decoration: BoxDecoration(color: _ShareColors.surface, borderRadius: BorderRadius.circular(10), border: Border.all(color: _ShareColors.border)),
            alignment: Alignment.center,
            child: iconWidget,
          ),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w500, color: _ShareColors.textPrimary)),
        ],
      ),
    );
  }
}
