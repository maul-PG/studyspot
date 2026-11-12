import 'package:flutter/material.dart';
import '../../models/bookmark_spot.dart';
import '../icons/studyspot_svg_icons.dart';
import '../inputs/app_button.dart';
import '../inputs/app_text_field.dart';

class _EditNoteColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color inset = Color(0xFFF8F9F7);
  static const Color border = Color(0xFFD8DCD6);
  static const Color handle = Color(0xFFCCD1CC);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class EditBookmarkBottomSheet extends StatefulWidget {
  final BookmarkSpot bookmark;
  final ValueChanged<String> onSaveNote;

  const EditBookmarkBottomSheet({
    super.key,
    required this.bookmark,
    required this.onSaveNote,
  });

  static Future<void> show(
    BuildContext context, {
    required BookmarkSpot bookmark,
    required ValueChanged<String> onSaveNote,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditBookmarkBottomSheet(
        bookmark: bookmark,
        onSaveNote: onSaveNote,
      ),
    );
  }

  @override
  State<EditBookmarkBottomSheet> createState() => _EditBookmarkBottomSheetState();
}

class _EditBookmarkBottomSheetState extends State<EditBookmarkBottomSheet> {
  late final TextEditingController _noteController;

  @override
  void initState() {
    super.initState();
    _noteController = TextEditingController(text: widget.bookmark.studyNote);
  }

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: _EditNoteColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: EdgeInsets.only(
        top: 12,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: _EditNoteColors.handle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Edit Catatan Target Nugas',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: _EditNoteColors.textPrimary,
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
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: _EditNoteColors.inset,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: _EditNoteColors.border),
            ),
            child: Text(
              '${widget.bookmark.name} • ${widget.bookmark.area}',
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: _EditNoteColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 14),
          AppTextField(
            label: 'Catatan / Target Belajar Offline',
            controller: _noteController,
            maxLines: 4,
            hint: 'Tuliskan target belajar kamu di sini...',
          ),
          const SizedBox(height: 20),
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
                  text: 'Simpan Perubahan',
                  variant: AppButtonVariant.primary,
                  onPressed: () {
                    widget.onSaveNote(_noteController.text.trim());
                    Navigator.pop(context);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
