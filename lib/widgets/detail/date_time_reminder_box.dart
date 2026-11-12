import 'package:flutter/material.dart';
import '../icons/studyspot_svg_icons.dart';
import '../inputs/app_button.dart';

class _ReminderBoxColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color inset = Color(0xFFF8F9F7);
  static const Color borderInset = Color(0xFFE4E7E2);
  static const Color textPrimary = Color(0xFF111412);
}

class DateTimeReminderBox extends StatelessWidget {
  final DateTime selectedDateTime;
  final VoidCallback onChangeDateTime;
  final VoidCallback onSaveReminder;
  final bool isSaving;

  const DateTimeReminderBox({
    super.key,
    required this.selectedDateTime,
    required this.onChangeDateTime,
    required this.onSaveReminder,
    this.isSaving = false,
  });

  String _formatDateTime(DateTime dt) {
    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'
    ];
    final dayName = days[dt.weekday - 1];
    final monthName = months[dt.month - 1];
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');

    return '$dayName, ${dt.day} $monthName ${dt.year} • $hour:$minute WIB';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _ReminderBoxColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _ReminderBoxColors.border, width: 1.0),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Simpan Pengingat Nugas',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: _ReminderBoxColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: _ReminderBoxColors.inset,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _ReminderBoxColors.borderInset,
                width: 1.0,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    StudySpotSvgIcons.getIcon(AppIconType.clock, size: 18),
                    const SizedBox(width: 8),
                    Text(
                      _formatDateTime(selectedDateTime),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _ReminderBoxColors.textPrimary,
                      ),
                    ),
                  ],
                ),
                InkWell(
                  onTap: onChangeDateTime,
                  borderRadius: BorderRadius.circular(4),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    child: Text(
                      'Ubah Waktu',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: _ReminderBoxColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          AppButton(
            text: 'Simpan Pengingat Nugas',
            onPressed: onSaveReminder,
            isLoading: isSaving,
            height: 48,
          ),
        ],
      ),
    );
  }
}
