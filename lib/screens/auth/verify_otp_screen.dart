import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/session_service.dart';
import '../../widgets/icons/studyspot_svg_icons.dart';
import '../../widgets/inputs/app_button.dart';
import '../../widgets/inputs/otp_digit_input_row.dart';
import '../../widgets/navigation/top_app_bar.dart';
import '../root_screen.dart';

class _OtpColors {
  static const Color canvas = Color(0xFFF2F4F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
  static const Color errBg = Color(0xFFFCE8E6);
  static const Color errText = Color(0xFFA62115);
}

class VerifyOtpScreen extends StatefulWidget {
  final String email;
  final String name;
  final String nim;
  final String prodi;
  final String username;
  final String password;

  const VerifyOtpScreen({
    super.key,
    required this.email,
    required this.name,
    required this.nim,
    required this.prodi,
    required this.username,
    required this.password,
  });

  @override
  State<VerifyOtpScreen> createState() => _VerifyOtpScreenState();
}

class _VerifyOtpScreenState extends State<VerifyOtpScreen> {
  String _enteredOtp = '';
  bool _isError = false;
  bool _isLoading = false;
  int _countdown = 45;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _timer?.cancel();
    setState(() => _countdown = 45);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_countdown > 0) {
        setState(() => _countdown--);
      } else {
        timer.cancel();
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _handleVerify() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 600));

    if (_enteredOtp.length == 6 && _enteredOtp != '842999') {
      final newUser = UserModel(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        name: widget.name,
        nim: widget.nim,
        prodi: widget.prodi,
        email: widget.email,
        username: widget.username,
        isVerified: true,
      );
      await SessionService.saveCurrentUser(newUser);
      await SessionService.setLoggedIn(true);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RootScreen()),
      );
    } else {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _OtpColors.canvas,
      appBar: const TopAppBar(
        variant: TopAppBarVariant.standardBack,
        title: 'Verifikasi Akun',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isError) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _OtpColors.errBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: _OtpColors.errText),
                  ),
                  child: Row(
                    children: [
                      StudySpotSvgIcons.getIcon(AppIconType.alertCircle, size: 20, color: _OtpColors.errText),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'Kode OTP tidak cocok atau telah kedaluwarsa. Silakan periksa kembali email Anda.',
                          style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: _OtpColors.errText),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2E9),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: Alignment.center,
                    child: StudySpotSvgIcons.getIcon(AppIconType.mail, size: 22, color: const Color(0xFF155E38)),
                  ),
                  const SizedBox(width: 14),
                  const Text(
                    'Masukkan Kode OTP',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _OtpColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              const Text(
                'Kode verifikasi 6-digit telah dikirimkan ke alamat email kampus Anda:',
                style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: _OtpColors.textSecondary),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: _OtpColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _OtpColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(widget.email, style: const TextStyle(fontFamily: 'Inter', fontSize: 13, fontWeight: FontWeight.w600)),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: const Text('Ubah', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 13, fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              OtpDigitInputRow(
                isError: _isError,
                onChanged: (val) => setState(() => _enteredOtp = val),
                onCompleted: (_) => _handleVerify(),
              ),
              const SizedBox(height: 16),
              Center(
                child: _countdown > 0
                    ? Text('Kirim ulang kode dalam 00:${_countdown.toString().padLeft(2, '0')}', style: const TextStyle(fontFamily: 'Inter', fontSize: 13))
                    : InkWell(
                        onTap: _startCountdown,
                        child: const Text('Kirim Ulang Kode OTP Sekarang', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 13, fontWeight: FontWeight.w700)),
                      ),
              ),
              const SizedBox(height: 24),
              AppButton(
                text: _isError ? 'Verifikasi Ulang Kode' : 'Verifikasi & Aktifkan Akun',
                isLoading: _isLoading,
                onPressed: _handleVerify,
              ),
              const SizedBox(height: 16),
              const Center(
                child: Text(
                  'Tidak menerima email? Periksa folder spam atau pastikan email kampus aktif.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: _OtpColors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
