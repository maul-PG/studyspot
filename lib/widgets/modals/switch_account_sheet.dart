import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../icons/studyspot_svg_icons.dart';
import '../inputs/app_button.dart';

class _SwitchAccountColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color handle = Color(0xFFCCD1CC);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
  static const Color activeBorder = Color(0xFF111412);
  static const Color activeTagBg = Color(0xFFE3F2E9);
  static const Color activeTagText = Color(0xFF155E38);
}

class SwitchAccountSheet extends StatelessWidget {
  final List<UserModel> accounts;
  final UserModel activeUser;
  final ValueChanged<UserModel> onSelectAccount;
  final VoidCallback onLoginNewAccount;
  final VoidCallback onClearSessions;

  const SwitchAccountSheet({
    super.key,
    required this.accounts,
    required this.activeUser,
    required this.onSelectAccount,
    required this.onLoginNewAccount,
    required this.onClearSessions,
  });

  static Future<void> show(
    BuildContext context, {
    required List<UserModel> accounts,
    required UserModel activeUser,
    required ValueChanged<UserModel> onSelectAccount,
    required VoidCallback onLoginNewAccount,
    required VoidCallback onClearSessions,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SwitchAccountSheet(
        accounts: accounts,
        activeUser: activeUser,
        onSelectAccount: onSelectAccount,
        onLoginNewAccount: onLoginNewAccount,
        onClearSessions: onClearSessions,
      ),
    );
  }

  String _getInitials(String name) {
    if (name.isEmpty) return 'M';
    final parts = name.trim().split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _SwitchAccountColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: _SwitchAccountColors.handle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pilih atau Ganti Akun Mahasiswa',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: _SwitchAccountColors.textPrimary,
                ),
              ),
              InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: StudySpotSvgIcons.getIcon(AppIconType.x, size: 20),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...accounts.map((user) {
            final isActive = user.nim == activeUser.nim;
            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: _SwitchAccountColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isActive
                      ? _SwitchAccountColors.activeBorder
                      : _SwitchAccountColors.border,
                  width: isActive ? 1.5 : 1.0,
                ),
              ),
              child: ListTile(
                onTap: () {
                  Navigator.pop(context);
                  onSelectAccount(user);
                },
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFFF2F4F0),
                  child: Text(
                    _getInitials(user.name),
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.w700,
                      color: _SwitchAccountColors.textPrimary,
                    ),
                  ),
                ),
                title: Text(
                  user.name,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                subtitle: Text(
                  'NIM: ${user.nim} • ${user.prodi}',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12,
                    color: _SwitchAccountColors.textSecondary,
                  ),
                ),
                trailing: isActive
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _SwitchAccountColors.activeTagBg,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFFA8D5BC)),
                        ),
                        child: const Text(
                          '• Aktif',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: _SwitchAccountColors.activeTagText,
                          ),
                        ),
                      )
                    : const Text(
                        'Ketuk untuk beralih',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11,
                          color: _SwitchAccountColors.textSecondary,
                        ),
                      ),
              ),
            );
          }),
          const SizedBox(height: 10),
          AppButton(
            text: '+ Masuk dengan Akun Mahasiswa Lain',
            variant: AppButtonVariant.outlined,
            onPressed: () {
              Navigator.pop(context);
              onLoginNewAccount();
            },
          ),
          const SizedBox(height: 10),
          AppButton(
            text: 'Hapus Sesi Tersimpan dari Perangkat',
            variant: AppButtonVariant.dangerOutlined,
            onPressed: () {
              Navigator.pop(context);
              onClearSessions();
            },
          ),
          const SizedBox(height: 14),
        ],
      ),
    );
  }
}
