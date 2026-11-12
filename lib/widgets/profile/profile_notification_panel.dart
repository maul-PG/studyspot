import 'package:flutter/material.dart';
import '../../services/notification_service.dart';
import '../feedback/feedback_state_card.dart';
import '../icons/studyspot_svg_icons.dart';
import '../inputs/app_button.dart';

class _NotifPanelColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class ProfileNotificationPanel extends StatelessWidget {
  const ProfileNotificationPanel({super.key});

  Future<void> _testInstantNotification(BuildContext context) async {
    await NotificationService.showInstantNotification(
      id: 99,
      title: 'Demo Modul VII: Notifikasi Instan StudySpot',
      body: 'Pengujian integrasi flutter_local_notifications berhasil!',
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      FeedbackStateCard.createSnackBar(
        message: 'Notifikasi instan berhasil dikirim ke perangkat!',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _NotifPanelColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _NotifPanelColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Panel Uji Notifikasi (Modul VII)',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: _NotifPanelColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Panel pengujian langsung untuk demonstrasi praktikum:',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: _NotifPanelColors.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          AppButton(
            text: 'Tes Notifikasi Instan',
            variant: AppButtonVariant.outlined,
            icon: AppIconType.bell,
            onPressed: () => _testInstantNotification(context),
          ),
        ],
      ),
    );
  }
}
