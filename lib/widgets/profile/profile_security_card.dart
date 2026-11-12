import 'package:flutter/material.dart';
import '../../services/session_service.dart';
import '../icons/studyspot_svg_icons.dart';

class _SecurityColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
  static const Color brandGreen = Color(0xFF155E38);
}

class ProfileSecurityCard extends StatefulWidget {
  final String nim;
  final bool initialBiometric;

  const ProfileSecurityCard({
    super.key,
    required this.nim,
    required this.initialBiometric,
  });

  @override
  State<ProfileSecurityCard> createState() => _ProfileSecurityCardState();
}

class _ProfileSecurityCardState extends State<ProfileSecurityCard> {
  late bool _biometric;

  @override
  void initState() {
    super.initState();
    _biometric = widget.initialBiometric;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _SecurityColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _SecurityColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StudySpotSvgIcons.getIcon(AppIconType.lock, size: 16, color: _SecurityColors.textPrimary),
              const SizedBox(width: 8),
              const Text(
                'Keamanan & Sesi Perangkat',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: _SecurityColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: _SecurityColors.brandGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Sesi SharedPreferences Aktif',
                    style: TextStyle(fontFamily: 'Inter', fontSize: 12),
                  ),
                ],
              ),
              Text(
                'NIM: ${widget.nim}',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  StudySpotSvgIcons.getIcon(AppIconType.fingerprint, size: 20),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text(
                        'Login Biometrik Sidik Jari',
                        style: TextStyle(
                          fontFamily: 'Plus Jakarta Sans',
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Masuk cepat tanpa mengetik sandi',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 11.5,
                          color: _SecurityColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Switch(
                value: _biometric,
                activeTrackColor: _SecurityColors.brandGreen,
                onChanged: (val) async {
                  setState(() => _biometric = val);
                  await SessionService.setBiometricEnabled(val);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
