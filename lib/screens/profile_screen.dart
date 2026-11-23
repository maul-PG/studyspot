import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/bookmark_spot.dart';
import '../../models/user_model.dart';
import '../../services/session_service.dart';
import '../../widgets/inputs/app_button.dart';
import '../../widgets/modals/confirmation_modal.dart';
import '../../widgets/profile/profile_notification_panel.dart';
import '../../widgets/profile/profile_security_card.dart';
import 'auth/login_screen.dart';
import 'edit_profile_screen.dart';

class _ProfileColors {
  static const Color canvas = Color(0xFFF2F4F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color inset = Color(0xFFF8F9F7);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class ProfileScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;

  const ProfileScreen({super.key, this.onNavigateToTab});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserModel? _user;
  bool _isBiometricEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final user = await SessionService.getCurrentUser();
    final bio = await SessionService.isBiometricEnabled();
    if (mounted) setState(() { _user = user; _isBiometricEnabled = bio; });
  }

  void _handleLogout() {
    ConfirmationModal.show(
      context,
      type: ConfirmationType.logout,
      onConfirm: () async {
        await SessionService.logout();
        if (!mounted) return;
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (route) => false,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = _user ?? SessionService.defaultUser;
    final box = Hive.box<BookmarkSpot>('bookmarks');

    final initials = user.name
        .split(' ')
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();

    return Scaffold(
      backgroundColor: _ProfileColors.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          children: [
            const Text(
              'Profil Mahasiswa',
              style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 20, fontWeight: FontWeight.w700, color: _ProfileColors.textPrimary),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _ProfileColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _ProfileColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: const Color(0xFF143D2B),
                        child: Text(
                          initials.isNotEmpty ? initials : 'SS',
                          style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(user.name, style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16, fontWeight: FontWeight.w700)),
                            const SizedBox(height: 2),
                            Text('NIM: ${user.nim} • ${user.prodi}\nUPN Veteran Yogyakarta', style: const TextStyle(fontFamily: 'Inter', fontSize: 12, color: _ProfileColors.textSecondary, height: 1.3)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: _ProfileColors.inset,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFE4E7E2)),
                    ),
                    child: const Text(
                      'Kelompok 1 Praktikum Mobile (Bersama Juan Titisan - 124240147)',
                      style: TextStyle(fontFamily: 'Inter', fontSize: 11.5, color: _ProfileColors.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const ProfileNotificationPanel(),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _ProfileColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _ProfileColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${box.length} Tempat', style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        const Text('Tersimpan di Hive Box', style: TextStyle(fontFamily: 'Inter', fontSize: 11.5, color: _ProfileColors.textSecondary)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: _ProfileColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _ProfileColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('1 Pengingat', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16, fontWeight: FontWeight.w700)),
                        SizedBox(height: 2),
                        Text('Sesi Nugas Terjadwal', style: TextStyle(fontFamily: 'Inter', fontSize: 11.5, color: _ProfileColors.textSecondary)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _ProfileColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _ProfileColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Pengelolaan Sesi Login', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 14.5, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  AppButton(
                    text: 'Keluar Akun',
                    variant: AppButtonVariant.dangerOutlined,
                    onPressed: _handleLogout,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            ProfileSecurityCard(nim: user.nim, initialBiometric: _isBiometricEnabled),
            const SizedBox(height: 12),
            AppButton(
              text: 'Edit Profil',
              variant: AppButtonVariant.outlined,
              onPressed: () async {
                final updated = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const EditProfileScreen()),
                );
                if (updated == true) _loadProfileData();
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
