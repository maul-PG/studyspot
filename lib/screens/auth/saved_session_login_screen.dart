import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/session_service.dart';
import '../../widgets/cards/saved_session_card.dart';
import '../../widgets/icons/studyspot_svg_icons.dart';
import '../../widgets/inputs/app_button.dart';
import '../../widgets/inputs/app_text_field.dart';
import '../../widgets/logo/studyspot_logo_widget.dart';
import '../../widgets/modals/biometric_trigger_sheet.dart';
import '../../widgets/modals/switch_account_sheet.dart';
import '../root_screen.dart';
import 'forgot_password_screen.dart';
import 'login_screen.dart';

class _SavedColors {
  static const Color canvas = Color(0xFFF2F4F0);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
  static const Color dividerLine = Color(0xFFD8DCD6);
}

class SavedSessionLoginScreen extends StatefulWidget {
  final UserModel initialUser;

  const SavedSessionLoginScreen({super.key, required this.initialUser});

  @override
  State<SavedSessionLoginScreen> createState() => _SavedSessionLoginScreenState();
}

class _SavedSessionLoginScreenState extends State<SavedSessionLoginScreen> {
  late UserModel _currentUser;
  final TextEditingController _passwordController =
      TextEditingController(text: 'password123');
  bool _isLoading = false;
  bool _isBiometricEnabled = true;
  List<UserModel> _savedAccounts = [];

  @override
  void initState() {
    super.initState();
    _currentUser = widget.initialUser;
    _loadSessionInfo();
  }

  Future<void> _loadSessionInfo() async {
    final bio = await SessionService.isBiometricEnabled();
    final accounts = await SessionService.getSavedAccounts();
    if (mounted) {
      setState(() {
        _isBiometricEnabled = bio;
        _savedAccounts = accounts;
      });
    }
  }

  Future<void> _handleQuickLogin() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 500));
    await SessionService.setLoggedIn(true);
    await SessionService.saveCurrentUser(_currentUser);
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const RootScreen()),
    );
  }

  void _openBiometricSheet() {
    BiometricTriggerSheet.show(
      context,
      onSuccess: _handleQuickLogin,
      onUsePassword: () {},
    );
  }

  void _openSwitchAccountSheet() {
    SwitchAccountSheet.show(
      context,
      accounts: _savedAccounts,
      activeUser: _currentUser,
      onSelectAccount: (user) {
        setState(() => _currentUser = user);
      },
      onLoginNewAccount: () {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      },
      onClearSessions: () async {
        await SessionService.removeSavedAccounts();
        await SessionService.setLoggedIn(false);
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _SavedColors.canvas,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),
              const StudySpotLogo(
                stage: LogoStage.lockup,
                size: 38,
                isHorizontal: true,
              ),
              const SizedBox(height: 28),
              const Text(
                'Selamat Datang Kembali',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: _SavedColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Sesi aktif ditemukan di perangkat ini. Silakan konfirmasi akun untuk masuk.',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w400,
                  color: _SavedColors.textSecondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              SavedSessionCard(
                user: _currentUser,
                isBiometricEnabled: _isBiometricEnabled,
                onSwitchAccount: _openSwitchAccountSheet,
              ),
              const SizedBox(height: 20),
              AppTextField(
                label: 'Kata Sandi',
                labelTrailing: InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ForgotPasswordScreen(),
                      ),
                    );
                  },
                  child: const Text(
                    'Lupa Kata Sandi?',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12.5,
                      color: _SavedColors.textSecondary,
                    ),
                  ),
                ),
                controller: _passwordController,
                isPassword: true,
                prefixIcon: AppIconType.lock,
              ),
              const SizedBox(height: 16),
              AppButton(
                text: 'Masuk Cepat',
                isLoading: _isLoading,
                onPressed: _handleQuickLogin,
              ),
              const SizedBox(height: 20),
              Row(
                children: const [
                  Expanded(child: Divider(color: _SavedColors.dividerLine)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'ATAU MASUK DENGAN',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _SavedColors.textSecondary,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: _SavedColors.dividerLine)),
                ],
              ),
              const SizedBox(height: 20),
              AppButton(
                text: 'Gunakan Biometrik Sidik Jari',
                variant: AppButtonVariant.outlined,
                icon: AppIconType.fingerprint,
                onPressed: _openBiometricSheet,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
