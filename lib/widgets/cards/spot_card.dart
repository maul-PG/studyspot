import 'package:flutter/material.dart';
import '../../models/spot_model.dart';
import '../../services/api_service.dart';
import '../badges/crowd_badge.dart';
import '../badges/spec_tag.dart';
import '../icons/studyspot_svg_icons.dart';
import 'architectural_grid_painter.dart';

class _SpotCardColors {
  static const Color surface = Color(0xFFFFFFFF), borderDefault = Color(0xFFD8DCD6);
  static const Color nearbyBorder = Color(0xFF143D2B), gridBg = Color(0xFFF9FAF8);
  static const Color gridLine = Color(0xFFE4E7E2), textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class SpotCard extends StatefulWidget {
  final SpotModel spot;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onBookmarkToggle;

  const SpotCard({
    super.key, required this.spot, required this.isBookmarked,
    required this.onTap, required this.onBookmarkToggle,
  });

  @override
  State<SpotCard> createState() => _SpotCardState();
}

class _SpotCardState extends State<SpotCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isNearby = (widget.spot.distanceMeters != null && widget.spot.distanceMeters! <= 500);

    return AnimatedScale(
      scale: _isPressed ? 0.98 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            color: _SpotCardColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isNearby ? _SpotCardColors.nearbyBorder : _SpotCardColors.borderDefault,
              width: isNearby ? 1.5 : 1.0,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [_buildHeader(), _buildBody(isNearby)],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final rawImg = widget.spot.imageUrl.split(',').first.trim();
    final imgUrl = ApiService.resolveImageUrl(rawImg);

    return SizedBox(
      height: 156,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            color: _SpotCardColors.gridBg,
            child: const CustomPaint(painter: ArchitecturalGridPainter(lineColor: _SpotCardColors.gridLine)),
          ),
          Image.asset(
            'assets/images/spots/spot_${widget.spot.id}.webp',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox.shrink(),
          ),
          if (imgUrl.isNotEmpty)
            Image.network(
              imgUrl,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              cacheWidth: 600,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
                colors: [Color(0x61000000), Colors.transparent, Color(0x73000000)],
                stops: [0.0, 0.5, 1.0],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CrowdBadge(status: widget.spot.crowdStatus),
                    InkWell(
                      onTap: widget.onBookmarkToggle,
                      borderRadius: BorderRadius.circular(22),
                      child: Container(
                        width: 40, height: 40, alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: widget.isBookmarked ? const Color(0xFFE7F0EB) : _SpotCardColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: widget.isBookmarked ? const Color(0xFF143D2B) : _SpotCardColors.borderDefault),
                        ),
                        child: StudySpotSvgIcons.getIcon(
                          AppIconType.bookmark, size: 18,
                          color: widget.isBookmarked ? const Color(0xFF143D2B) : _SpotCardColors.textPrimary,
                          fillColor: widget.isBookmarked ? const Color(0xFF143D2B) : null,
                        ),
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: _SpotCardColors.surface, borderRadius: BorderRadius.circular(6)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StudySpotSvgIcons.getIcon(AppIconType.bookmark, size: 12),
                          const SizedBox(width: 4),
                          Text('${widget.spot.rating} (${widget.spot.reviewCount} ulasan)',
                            style: const TextStyle(fontFamily: 'Inter', fontSize: 11.5, fontWeight: FontWeight.w600, color: _SpotCardColors.textPrimary)),
                        ],
                      ),
                    ),
                    if (widget.spot.area.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: const Color(0x99000000), borderRadius: BorderRadius.circular(6)),
                        child: Text(widget.spot.area, style: const TextStyle(fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white)),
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

  Widget _buildBody(bool isNearby) {
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  widget.spot.name,
                  style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16.5, fontWeight: FontWeight.w700, color: _SpotCardColors.textPrimary),
                ),
              ),
              const SizedBox(width: 8),
              SpecTag(label: widget.spot.category, isNearbyHighlight: isNearby),
            ],
          ),
          const SizedBox(height: 4),
          Text(widget.spot.address, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontFamily: 'Inter', fontSize: 12.5, color: _SpotCardColors.textSecondary)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6, runSpacing: 6,
            children: [
              SpecTag(icon: AppIconType.wifi, label: widget.spot.wifiSpeed),
              SpecTag(icon: AppIconType.plug, label: widget.spot.powerOutlets),
              SpecTag(icon: AppIconType.clock, label: widget.spot.openingHours),
            ],
          ),
        ],
      ),
    );
  }
}
