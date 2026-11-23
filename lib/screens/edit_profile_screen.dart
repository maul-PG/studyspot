import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../widgets/feedback/feedback_state_card.dart';
import '../../widgets/inputs/app_button.dart';
import '../../widgets/inputs/app_text_field.dart';
import '../../widgets/navigation/top_app_bar.dart';

class _EditProfileColors {
  static const Color canvas = Color(0xFFF2F4F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _nimController = TextEditingController();
  final TextEditingController _prodiController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _newPassController = TextEditingController();

  UserModel? _currentUser;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final user = await SessionService.getCurrentUser() ?? SessionService.defaultUser;
    _currentUser = user;
    _nameController.text = user.name;
    _nimController.text = user.nim;
    _prodiController.text = user.prodi;
    _usernameController.text = user.username;
    setState(() {});
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nimController.dispose();
    _prodiController.dispose();
    _usernameController.dispose();
    _newPassController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (_currentUser == null) return;
    setState(() => _isLoading = true);

    final name = _nameController.text.trim();
    final prodi = _prodiController.text.trim();
    final username = _usernameController.text.trim();
    final newPass = _newPassController.text.trim();

    final updated = _currentUser!.copyWith(name: name, prodi: prodi, username: username);

    await ApiService.updateProfile(
      id: _currentUser!.id,
      name: name,
      prodi: prodi,
      username: username,
      password: newPass.isNotEmpty ? newPass : null,
    );

    await SessionService.saveCurrentUser(updated);
    if (!mounted) return;
    setState(() => _isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      FeedbackStateCard.createSnackBar(message: 'Profil mahasiswa berhasil diperbarui!'),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final initials = (_currentUser?.name ?? 'RM')
        .split(' ')
        .where((s) => s.isNotEmpty)
        .take(2)
        .map((s) => s[0].toUpperCase())
        .join();

    return Scaffold(
      backgroundColor: _EditProfileColors.canvas,
      appBar: const TopAppBar(
        variant: TopAppBarVariant.standardBack,
        title: 'Edit Profil Mahasiswa',
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _EditProfileColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _EditProfileColors.border),
            ),
            child: Column(
              children: [
                Center(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 36,
                        backgroundColor: _EditProfileColors.textPrimary,
                        child: Text(
                          initials.isNotEmpty ? initials : 'SS',
                          style: const TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Foto Profil Akun Mahasiswa',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: _EditProfileColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                AppTextField(label: 'Nama Lengkap', controller: _nameController),
                const SizedBox(height: 12),
                AppTextField(label: 'Nomor Induk Mahasiswa', controller: _nimController, isReadOnly: true),
                const SizedBox(height: 12),
                AppTextField(label: 'Program Studi', controller: _prodiController),
                const SizedBox(height: 12),
                AppTextField(label: 'Username', controller: _usernameController),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Password Baru (Opsional)',
                  controller: _newPassController,
                  hint: 'Kosongkan jika tidak ingin mengubah',
                  isPassword: true,
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        text: 'Batal',
                        variant: AppButtonVariant.outlined,
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppButton(
                        text: 'Simpan Profil',
                        isLoading: _isLoading,
                        onPressed: _handleSave,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
