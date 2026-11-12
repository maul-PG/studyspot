import 'package:flutter/material.dart';
import '../../services/biometric_service.dart';
import '../icons/studyspot_svg_icons.dart';
import '../inputs/app_button.dart';

enum BiometricPromptState { scanning, success, failed }

class _BiometricSheetColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color handle = Color(0xFFCCD1CC);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
  static const Color successGreen = Color(0xFF155E38);
  static const Color successBg = Color(0xFFE3F2E9);
  static const Color failedRed = Color(0xFFA62115);
}

class BiometricTriggerSheet extends StatefulWidget {
  final VoidCallback onSuccess;
  final VoidCallback onUsePassword;

  const BiometricTriggerSheet({
    super.key,
    required this.onSuccess,
    required this.onUsePassword,
  });

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onSuccess,
    required VoidCallback onUsePassword,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BiometricTriggerSheet(
        onSuccess: onSuccess,
        onUsePassword: onUsePassword,
      ),
    );
  }

  @override
  State<BiometricTriggerSheet> createState() => _BiometricTriggerSheetState();
}

class _BiometricTriggerSheetState extends State<BiometricTriggerSheet> {
  BiometricPromptState _state = BiometricPromptState.scanning;

  @override
  void initState() {
    super.initState();
    _triggerBiometric();
  }

  Future<void> _triggerBiometric() async {
    setState(() => _state = BiometricPromptState.scanning);
    final success = await BiometricService.authenticate();
    if (!mounted) return;

    if (success) {
      setState(() => _state = BiometricPromptState.success);
      await Future.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      Navigator.pop(context);
      widget.onSuccess();
    } else {
      setState(() => _state = BiometricPromptState.failed);
    }
  }

  @override
  Widget build(BuildContext context) {
    Color iconBorderColor = _BiometricSheetColors.textPrimary;
    Color iconColor = _BiometricSheetColors.textPrimary;
    String subtitle = 'Sentuh sensor sidik jari perangkat Anda untuk masuk';
    Color subtitleColor = _BiometricSheetColors.textSecondary;

    if (_state == BiometricPromptState.success) {
      iconBorderColor = _BiometricSheetColors.successGreen;
      iconColor = _BiometricSheetColors.successGreen;
      subtitle = 'Sidik jari terverifikasi. Membuka sesi...';
      subtitleColor = _BiometricSheetColors.successGreen;
    } else if (_state == BiometricPromptState.failed) {
      iconBorderColor = _BiometricSheetColors.failedRed;
      iconColor = _BiometricSheetColors.failedRed;
      subtitle = 'Sidik jari tidak dikenali. Silakan coba lagi';
      subtitleColor = _BiometricSheetColors.failedRed;
    }

    return Container(
      decoration: const BoxDecoration(
        color: _BiometricSheetColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 36,
            height: 4,
            decoration: BoxDecoration(
              color: _BiometricSheetColors.handle,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Verifikasi Biometrik',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _BiometricSheetColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: subtitleColor,
            ),
          ),
          const SizedBox(height: 28),
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: iconBorderColor, width: 2.0),
            ),
            alignment: Alignment.center,
            child: StudySpotSvgIcons.getIcon(
              AppIconType.fingerprint,
              size: 40,
              color: iconColor,
            ),
          ),
          const SizedBox(height: 28),
          if (_state == BiometricPromptState.scanning)
            AppButton(
              text: 'Gunakan Kata Sandi',
              variant: AppButtonVariant.outlined,
              onPressed: () {
                Navigator.pop(context);
                widget.onUsePassword();
              },
            )
          else if (_state == BiometricPromptState.success)
            Container(
              height: 48,
              width: double.infinity,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: _BiometricSheetColors.successBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _BiometricSheetColors.successGreen),
              ),
              child: const Text(
                'Melanjutkan ke Beranda...',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _BiometricSheetColors.successGreen,
                ),
              ),
            )
          else
            AppButton(
              text: 'Coba Lagi Sidik Jari',
              variant: AppButtonVariant.primary,
              onPressed: _triggerBiometric,
            ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Batal & Kembali ke Login Manual',
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: _BiometricSheetColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}
