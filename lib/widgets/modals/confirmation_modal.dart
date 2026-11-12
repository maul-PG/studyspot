import 'package:flutter/material.dart';
import '../icons/studyspot_svg_icons.dart';
import '../inputs/app_button.dart';

enum ConfirmationType { deleteBookmark, logout }

class _ConfirmColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
  static const Color redSoftBg = Color(0xFFFCE8E6);
  static const Color redBorder = Color(0xFFA62115);
  static const Color warmSoftBg = Color(0xFFFEF3E2);
  static const Color warmBorder = Color(0xFF8C4700);
}

class ConfirmationModal extends StatelessWidget {
  final ConfirmationType type;
  final String? itemName;
  final VoidCallback onConfirm;

  const ConfirmationModal({
    super.key,
    required this.type,
    this.itemName,
    required this.onConfirm,
  });

  static Future<bool?> show(
    BuildContext context, {
    required ConfirmationType type,
    String? itemName,
    required VoidCallback onConfirm,
  }) {
    return showDialog<bool>(
      context: context,
      barrierColor: const Color(0x7A111412),
      builder: (_) => ConfirmationModal(
        type: type,
        itemName: itemName,
        onConfirm: onConfirm,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDelete = type == ConfirmationType.deleteBookmark;

    final title = isDelete
        ? 'Hapus Tempat dari Favorit?'
        : 'Keluar dari Akun?';

    final body = isDelete
        ? '${itemName ?? "Tempat ini"} beserta catatan target nugas di dalamnya akan dihapus permanen dari penyimpanan offline.'
        : 'Sesi login Anda akan diakhiri. Data tempat favorit yang tersimpan secara offline tetap aman di perangkat ini.';

    final confirmText = isDelete ? 'Ya, Hapus' : 'Keluar Akun';

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: _ConfirmColors.surface,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDelete
                        ? _ConfirmColors.redSoftBg
                        : _ConfirmColors.warmSoftBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: StudySpotSvgIcons.getIcon(
                    isDelete ? AppIconType.trash2 : AppIconType.logOut,
                    size: 22,
                    color: isDelete
                        ? _ConfirmColors.redBorder
                        : _ConfirmColors.warmBorder,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 16.5,
                      fontWeight: FontWeight.w700,
                      color: _ConfirmColors.textPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              body,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 13,
                fontWeight: FontWeight.w400,
                color: _ConfirmColors.textSecondary,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    text: 'Batal',
                    variant: AppButtonVariant.outlined,
                    onPressed: () => Navigator.pop(context, false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    text: confirmText,
                    variant: AppButtonVariant.dangerSolid,
                    onPressed: () {
                      Navigator.pop(context, true);
                      onConfirm();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
