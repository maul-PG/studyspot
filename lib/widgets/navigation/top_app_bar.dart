import 'package:flutter/material.dart';
import '../icons/studyspot_svg_icons.dart';

enum TopAppBarVariant { homeHeader, standardBack, detailActions }

class _TopBarColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class TopAppBar extends StatelessWidget implements PreferredSizeWidget {
  final TopAppBarVariant variant;
  final String title;
  final String? subtitle;
  final Widget? trailingBadge;
  final VoidCallback? onBack;
  final VoidCallback? onActionAdd;
  final VoidCallback? onActionBookmark;
  final VoidCallback? onActionShare;
  final bool isBookmarked;

  const TopAppBar({
    super.key,
    this.variant = TopAppBarVariant.standardBack,
    this.title = '',
    this.subtitle,
    this.trailingBadge,
    this.onBack,
    this.onActionAdd,
    this.onActionBookmark,
    this.onActionShare,
    this.isBookmarked = false,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  Widget _buildCircularButton({
    required Widget child,
    required VoidCallback? onTap,
    Color? borderColor,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        width: 44,
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: _TopBarColors.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: borderColor ?? _TopBarColors.border,
            width: 1.0,
          ),
        ),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Container(
        height: preferredSize.height,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        color: Colors.transparent,
        alignment: Alignment.center,
        child: _buildContent(context),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    switch (variant) {
      case TopAppBarVariant.homeHeader:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: _TopBarColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle ?? 'Sistem Informasi • UPN Veteran',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: _TopBarColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: onActionAdd,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(
                  color: _TopBarColors.surface,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _TopBarColors.border, width: 1.0),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StudySpotSvgIcons.getIcon(AppIconType.plus, size: 16),
                    const SizedBox(width: 6),
                    const Text(
                      'Tambah',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: _TopBarColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );

      case TopAppBarVariant.detailActions:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildCircularButton(
              onTap: onBack ?? () => Navigator.maybePop(context),
              child: StudySpotSvgIcons.getIcon(AppIconType.arrowLeft, size: 20),
            ),
            Text(
              title.isNotEmpty ? title : 'Rincian Tempat',
              style: const TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 16.5,
                fontWeight: FontWeight.w700,
                color: _TopBarColors.textPrimary,
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (onActionBookmark != null) ...[
                  _buildCircularButton(
                    onTap: onActionBookmark,
                    borderColor: isBookmarked ? const Color(0xFF143D2B) : null,
                    child: StudySpotSvgIcons.getIcon(
                      AppIconType.bookmark,
                      size: 20,
                      color: isBookmarked ? const Color(0xFF143D2B) : null,
                      fillColor: isBookmarked ? const Color(0xFF143D2B) : null,
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                _buildCircularButton(
                  onTap: onActionShare,
                  child: StudySpotSvgIcons.getIcon(AppIconType.share2, size: 20),
                ),
              ],
            ),
          ],
        );

      case TopAppBarVariant.standardBack:
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _buildCircularButton(
              onTap: onBack ?? () => Navigator.maybePop(context),
              child: StudySpotSvgIcons.getIcon(AppIconType.arrowLeft, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: _TopBarColors.textPrimary,
                ),
              ),
            ),
            if (trailingBadge != null) trailingBadge!,
          ],
        );
    }
  }
}
