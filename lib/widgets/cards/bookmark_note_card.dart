import 'package:flutter/material.dart';
import '../../models/bookmark_spot.dart';
import '../badges/crowd_badge.dart';
import '../icons/studyspot_svg_icons.dart';

class _BookmarkCardColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color inset = Color(0xFFF8F9F7);
  static const Color borderDefault = Color(0xFFD8DCD6);
  static const Color borderInset = Color(0xFFE4E7E2);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
  static const Color danger = Color(0xFFA62115);
  static const Color brandPrimary = Color(0xFF143D2B);
}

class BookmarkNoteCard extends StatelessWidget {
  final BookmarkSpot bookmark;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onOpenDetail;

  const BookmarkNoteCard({
    super.key,
    required this.bookmark,
    required this.onEdit,
    required this.onDelete,
    required this.onOpenDetail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _BookmarkCardColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _BookmarkCardColors.borderDefault, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  bookmark.name,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _BookmarkCardColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              CrowdBadge(status: bookmark.crowdStatus, showCapacityBar: false),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${bookmark.wifiSpeed} • ${bookmark.powerOutlets} • ${bookmark.area}',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              color: _BookmarkCardColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _BookmarkCardColors.inset,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: _BookmarkCardColors.borderInset,
                width: 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Catatan / Target Nugas:',
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: _BookmarkCardColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  bookmark.studyNote.isNotEmpty
                      ? bookmark.studyNote
                      : 'Belum ada catatan target nugas untuk tempat ini.',
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: _BookmarkCardColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: AppIconType.edit2,
                  label: 'Edit Catatan',
                  textColor: _BookmarkCardColors.textPrimary,
                  borderColor: _BookmarkCardColors.borderDefault,
                  bgColor: _BookmarkCardColors.surface,
                  onTap: onEdit,
                ),
              ),
              const SizedBox(width: 8),
              _buildActionButton(
                icon: AppIconType.trash2,
                label: 'Hapus',
                textColor: _BookmarkCardColors.danger,
                borderColor: _BookmarkCardColors.danger,
                bgColor: _BookmarkCardColors.surface,
                onTap: onDelete,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildActionButton(
                  label: 'Buka Detail',
                  textColor: Colors.white,
                  borderColor: _BookmarkCardColors.brandPrimary,
                  bgColor: _BookmarkCardColors.brandPrimary,
                  onTap: onOpenDetail,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    AppIconType? icon,
    required String label,
    required Color textColor,
    required Color borderColor,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: borderColor, width: 1.0),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              StudySpotSvgIcons.getIcon(icon, size: 16, color: textColor),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
