import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/feedback/feedback_state_card.dart';
import '../../widgets/icons/studyspot_svg_icons.dart';
import '../../widgets/inputs/app_button.dart';
import '../../widgets/inputs/app_text_field.dart';
import '../../widgets/navigation/top_app_bar.dart';
import 'reset_password_screen.dart';

class _ForgotColors {
  static const Color canvas = Color(0xFFF2F4F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final TextEditingController _identifierController = TextEditingController(
    text: 'rafii.124240138@student.upnyk.ac.id',
  );
  bool _isLoading = false;

  @override
  void dispose() {
    _identifierController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    final text = _identifierController.text.trim();
    if (text.isEmpty) return;

    setState(() => _isLoading = true);
    final res = await ApiService.forgotPassword(text);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (res['success'] == true) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(identifier: text),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        FeedbackStateCard.createSnackBar(
          message: res['message']?.toString() ?? 'Akun atau email tidak ditemukan.',
          isError: true,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ForgotColors.canvas,
      appBar: const TopAppBar(
        variant: TopAppBarVariant.standardBack,
        title: 'Pemulihan Kata Sandi',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _ForgotColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _ForgotColors.border, width: 1.0),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF2F4F0),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: StudySpotSvgIcons.getIcon(
                            AppIconType.key,
                            size: 22,
                            color: _ForgotColors.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Atur Ulang Kata Sandi Akun',
                            style: TextStyle(
                              fontFamily: 'Plus Jakarta Sans',
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: _ForgotColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Masukkan email institusi atau NIM yang terdaftar. Kami akan mengirimkan kode OTP pemulihan.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: _ForgotColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                    AppTextField(
                      label: 'Email Mahasiswa / NIM',
                      controller: _identifierController,
                    ),
                    const SizedBox(height: 18),
                    AppButton(
                      text: 'Kirim Kode Pemulihan',
                      isLoading: _isLoading,
                      onPressed: _handleSubmit,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  StudySpotSvgIcons.getIcon(
                    AppIconType.alertCircle,
                    size: 16,
                    color: _ForgotColors.textSecondary,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Verifikasi dilindungi sistem SSO UPN "Veteran" Yogyakarta',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        color: _ForgotColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
