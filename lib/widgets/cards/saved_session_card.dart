import 'package:flutter/material.dart';
import '../../models/user_model.dart';
import '../icons/studyspot_svg_icons.dart';

class _SavedSessionColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color inset = Color(0xFFF8F9F7);
  static const Color borderInset = Color(0xFFE4E7E2);
  static const Color avatarBg = Color(0xFFE3F2E9);
  static const Color avatarText = Color(0xFF155E38);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
  static const Color brandGreen = Color(0xFF155E38);
  static const Color textMuted = Color(0xFF8A918B);
}

class SavedSessionCard extends StatelessWidget {
  final UserModel user;
  final bool isBiometricEnabled;
  final VoidCallback onSwitchAccount;

  const SavedSessionCard({
    super.key,
    required this.user,
    this.isBiometricEnabled = true,
    required this.onSwitchAccount,
  });

  String _getInitials(String name) {
    if (name.isEmpty) return 'ST';
    final parts = name.trim().split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _SavedSessionColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _SavedSessionColors.border, width: 1.0),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: _SavedSessionColors.avatarBg,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  _getInitials(user.name),
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _SavedSessionColors.avatarText,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: _SavedSessionColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.email.isNotEmpty ? user.email : 'NIM: ${user.nim}',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: _SavedSessionColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: onSwitchAccount,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 38,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _SavedSessionColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _SavedSessionColors.border,
                      width: 1.0,
                    ),
                  ),
                  child: const Text(
                    'Ganti',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: _SavedSessionColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _SavedSessionColors.inset,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _SavedSessionColors.borderInset,
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: _SavedSessionColors.brandGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Sesi SharedPreferences',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: _SavedSessionColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isBiometricEnabled)
                      StudySpotSvgIcons.getIcon(
                        AppIconType.fingerprint,
                        size: 16,
                        color: _SavedSessionColors.brandGreen,
                      ),
                    const SizedBox(width: 6),
                    Text(
                      isBiometricEnabled ? 'Biometrik Aktif' : 'Biometrik Nonaktif',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isBiometricEnabled
                            ? _SavedSessionColors.brandGreen
                            : _SavedSessionColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
