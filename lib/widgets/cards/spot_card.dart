import 'package:flutter/material.dart';
import '../../models/spot_model.dart';
import '../badges/crowd_badge.dart';
import '../badges/spec_tag.dart';
import '../icons/studyspot_svg_icons.dart';
import 'architectural_grid_painter.dart';

class _SpotCardColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color borderDefault = Color(0xFFD8DCD6);
  static const Color nearbyBorder = Color(0xFFA8D5BC);
  static const Color gridBg = Color(0xFFF9FAF8);
  static const Color gridLine = Color(0xFFE4E7E2);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class SpotCard extends StatefulWidget {
  final SpotModel spot;
  final bool isBookmarked;
  final VoidCallback onTap;
  final VoidCallback onBookmarkToggle;

  const SpotCard({
    super.key,
    required this.spot,
    required this.isBookmarked,
    required this.onTap,
    required this.onBookmarkToggle,
  });

  @override
  State<SpotCard> createState() => _SpotCardState();
}

class _SpotCardState extends State<SpotCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final isNearby = (widget.spot.distanceMeters != null &&
        widget.spot.distanceMeters! <= 500);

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
              color: isNearby
                  ? _SpotCardColors.nearbyBorder
                  : _SpotCardColors.borderDefault,
              width: isNearby ? 1.5 : 1.0,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(isNearby),
              _buildBody(isNearby),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isNearby) {
    return Container(
      height: 156,
      width: double.infinity,
      color: _SpotCardColors.gridBg,
      child: CustomPaint(
        painter: const ArchitecturalGridPainter(lineColor: _SpotCardColors.gridLine),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CrowdBadge(status: widget.spot.crowdStatus),
                  InkWell(
                    onTap: widget.onBookmarkToggle,
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _SpotCardColors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: widget.isBookmarked
                              ? const Color(0xFF143D2B)
                              : _SpotCardColors.borderDefault,
                        ),
                      ),
                      child: StudySpotSvgIcons.getIcon(
                        AppIconType.bookmark,
                        size: 20,
                        color: widget.isBookmarked
                            ? const Color(0xFF143D2B)
                            : _SpotCardColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _SpotCardColors.surface,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: _SpotCardColors.borderDefault),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    StudySpotSvgIcons.getIcon(AppIconType.bookmark, size: 12),
                    const SizedBox(width: 4),
                    Text(
                      '${widget.spot.rating} (${widget.spot.reviewCount} ulasan)',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: _SpotCardColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(bool isNearby) {
    String distStr = '180m Dekat';
    if (widget.spot.distanceMeters != null) {
      distStr = widget.spot.distanceMeters! < 1000
          ? '${widget.spot.distanceMeters!.round()}m Dekat'
          : '${(widget.spot.distanceMeters! / 1000).toStringAsFixed(1)} km';
    }

    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  widget.spot.name,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: _SpotCardColors.textPrimary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                widget.spot.category == 'Coworking' ? 'Coworking Space' : widget.spot.category,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: _SpotCardColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            widget.spot.address,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              color: _SpotCardColors.textSecondary,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              SpecTag(label: widget.spot.wifiSpeed, icon: AppIconType.wifi),
              SpecTag(label: widget.spot.powerOutlets, icon: AppIconType.plug),
              if (isNearby)
                SpecTag(label: distStr, icon: AppIconType.mapPin, isNearbyHighlight: true)
              else
                SpecTag(label: widget.spot.area),
            ],
          ),
        ],
      ),
    );
  }
}
