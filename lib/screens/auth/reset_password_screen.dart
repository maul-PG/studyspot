import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/feedback/feedback_state_card.dart';
import '../../widgets/icons/studyspot_svg_icons.dart';
import '../../widgets/inputs/app_button.dart';
import '../../widgets/inputs/app_text_field.dart';
import '../../widgets/navigation/top_app_bar.dart';
import 'login_screen.dart';

class _ResetColors {
  static const Color canvas = Color(0xFFF2F4F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
  static const Color tagBg = Color(0xFFE3F2E9);
  static const Color tagBorder = Color(0xFF155E38);
  static const Color tagText = Color(0xFF155E38);
}

class ResetPasswordScreen extends StatefulWidget {
  final String identifier;
  const ResetPasswordScreen({super.key, required this.identifier});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _passController = TextEditingController(text: 'studyspot2026');
  final TextEditingController _confirmController = TextEditingController(text: 'studyspot2026');
  bool _isLoading = false;

  @override
  void dispose() {
    _otpController.dispose();
    _passController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showSuccessModal() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: const Color(0x7A111412),
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(color: _ResetColors.surface, borderRadius: BorderRadius.circular(16)),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _ResetColors.tagBorder, width: 2)),
                alignment: Alignment.center,
                child: StudySpotSvgIcons.getIcon(AppIconType.check, size: 26, color: _ResetColors.tagText),
              ),
              const SizedBox(height: 16),
              const Text('Kata Sandi Berhasil Diperbarui', textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 17, fontWeight: FontWeight.w700, color: _ResetColors.textPrimary)),
              const SizedBox(height: 8),
              const Text('Silakan masuk kembali menggunakan kata sandi baru Anda.', textAlign: TextAlign.center,
                style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: _ResetColors.textSecondary)),
              const SizedBox(height: 24),
              AppButton(
                text: 'Kembali ke Halaman Masuk',
                onPressed: () => Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginScreen()), (route) => false),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    final otp = _otpController.text.trim();
    final pass = _passController.text.trim();
    final confirm = _confirmController.text.trim();

    if (otp.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        FeedbackStateCard.createSnackBar(message: 'Masukkan 6 digit kode OTP dari email.', isError: true),
      );
      return;
    }
    if (pass.length < 6 || pass != confirm) {
      ScaffoldMessenger.of(context).showSnackBar(
        FeedbackStateCard.createSnackBar(message: 'Kata sandi tidak cocok atau kurang dari 6 karakter.', isError: true),
      );
      return;
    }

    setState(() => _isLoading = true);
    final res = await ApiService.resetPassword(email: widget.identifier, otpCode: otp, newPassword: pass);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (res['success'] == true) {
      _showSuccessModal();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        FeedbackStateCard.createSnackBar(message: res['message']?.toString() ?? 'Gagal mereset kata sandi.', isError: true),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ResetColors.canvas,
      appBar: const TopAppBar(variant: TopAppBarVariant.standardBack, title: 'Buat Kata Sandi Baru'),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: _ResetColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: _ResetColors.border)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(color: _ResetColors.tagBg, borderRadius: BorderRadius.circular(8), border: Border.all(color: _ResetColors.tagBorder)),
                  child: Row(
                    children: [
                      StudySpotSvgIcons.getIcon(AppIconType.checkCircle, size: 18, color: _ResetColors.tagText),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('OTP Terkirim ke ${widget.identifier}',
                          style: const TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, color: _ResetColors.tagText), overflow: TextOverflow.ellipsis),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(label: 'Kode OTP 6-Digit', controller: _otpController, keyboardType: TextInputType.number, hint: 'Masukkan 6 digit kode OTP'),
                const SizedBox(height: 12),
                AppTextField(label: 'Kata Sandi Baru', controller: _passController, isPassword: true),
                const SizedBox(height: 12),
                AppTextField(label: 'Konfirmasi Kata Sandi Baru', controller: _confirmController, isPassword: true),
                const SizedBox(height: 8),
                const Text('Minimal 6 karakter, kombinasi huruf & angka', style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: _ResetColors.textSecondary)),
                const SizedBox(height: 20),
                AppButton(text: 'Simpan Kata Sandi Baru', isLoading: _isLoading, onPressed: _handleSubmit),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
