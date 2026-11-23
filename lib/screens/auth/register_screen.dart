import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../widgets/feedback/feedback_state_card.dart';
import '../../widgets/inputs/app_button.dart';
import '../../widgets/inputs/app_text_field.dart';
import '../../widgets/navigation/top_app_bar.dart';
import 'login_screen.dart';
import 'verify_otp_screen.dart';

class _RegisterColors {
  static const Color canvas = Color(0xFFF2F4F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController(text: 'Juan Titisan');
  final TextEditingController _nimController = TextEditingController(text: '124240147');
  final TextEditingController _prodiController = TextEditingController(text: 'Sistem Informasi');
  final TextEditingController _emailController = TextEditingController(text: 'juan.124240147@student.upnyk.ac.id');
  final TextEditingController _usernameController = TextEditingController(text: 'juan');
  final TextEditingController _passwordController = TextEditingController(text: 'password123');
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _prodiController.dispose();
    _emailController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final name = _nameController.text.trim();
    final nim = _nimController.text.trim();
    final prodi = _prodiController.text.trim();
    final email = _emailController.text.trim();
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (name.isEmpty || email.isEmpty || username.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        FeedbackStateCard.createSnackBar(message: 'Harap lengkapi semua kolom wajib.', isError: true),
      );
      return;
    }

    setState(() => _isLoading = true);
    final res = await ApiService.register({
      'name': name,
      'nim': nim,
      'prodi': prodi,
      'email': email,
      'username': username,
      'password': password,
    });
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (res['success'] == true) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => VerifyOtpScreen(email: email),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        FeedbackStateCard.createSnackBar(
          message: res['message']?.toString() ?? 'Pendaftaran gagal.',
          isError: true,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _RegisterColors.canvas,
      appBar: const TopAppBar(
        variant: TopAppBarVariant.standardBack,
        title: 'Daftar Akun Mahasiswa',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _RegisterColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: _RegisterColors.border, width: 1.0),
                ),
                child: Column(
                  children: [
                    AppTextField(label: 'Nama Lengkap', controller: _nameController),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Nomor Induk Mahasiswa (NIM)',
                      controller: _nimController,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(label: 'Program Studi', controller: _prodiController),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Email Mahasiswa (UPN "Veteran" Yogyakarta)',
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: 12),
                    AppTextField(label: 'Username', controller: _usernameController),
                    const SizedBox(height: 12),
                    AppTextField(
                      label: 'Password',
                      controller: _passwordController,
                      isPassword: true,
                    ),
                    const SizedBox(height: 18),
                    AppButton(
                      text: 'Lanjut Verifikasi Email',
                      isLoading: _isLoading,
                      onPressed: _handleRegister,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Sudah punya akun? ',
                    style: TextStyle(fontFamily: 'Inter', fontSize: 13, color: _RegisterColors.textSecondary),
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    child: const Text(
                      'Masuk Sekarang',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _RegisterColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
