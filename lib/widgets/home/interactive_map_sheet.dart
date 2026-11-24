import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../models/spot_model.dart';
import '../icons/studyspot_svg_icons.dart';
import 'map_spot_preview_card.dart';

class InteractiveMapSheet extends StatefulWidget {
  final List<SpotModel> spots;
  final ValueChanged<int> onSelectSpot;

  const InteractiveMapSheet({super.key, required this.spots, required this.onSelectSpot});

  static void show(BuildContext context, List<SpotModel> spots, ValueChanged<int> onSelect) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => InteractiveMapSheet(spots: spots, onSelectSpot: onSelect),
    );
  }

  @override
  State<InteractiveMapSheet> createState() => _InteractiveMapSheetState();
}

class _InteractiveMapSheetState extends State<InteractiveMapSheet> {
  static const LatLng _upnCenter = LatLng(-7.75982, 110.40915);
  final MapController _mapController = MapController();
  SpotModel? _selectedSpot;

  @override
  void initState() {
    super.initState();
    if (widget.spots.isNotEmpty) _selectedSpot = widget.spots.first;
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _onMarkerTapped(SpotModel spot) {
    setState(() => _selectedSpot = spot);
    _mapController.move(LatLng(spot.latitude, spot.longitude), 14.5);
  }

  Marker _buildUpnMarker() {
    return Marker(
      point: _upnCenter,
      width: 32,
      height: 32,
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF143D2B),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 4, offset: Offset(0, 2))],
        ),
        alignment: Alignment.center,
        child: StudySpotSvgIcons.getIcon(AppIconType.compass, size: 16, color: Colors.white),
      ),
    );
  }

  Marker _buildSpotMarker(SpotModel spot) {
    final isSelected = _selectedSpot?.id == spot.id;
    final size = isSelected ? 34.0 : 26.0;

    return Marker(
      point: LatLng(spot.latitude, spot.longitude),
      width: size,
      height: size,
      child: GestureDetector(
        onTap: () => _onMarkerTapped(spot),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF143D2B) : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFF143D2B), width: 2),
            boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 4, offset: Offset(0, 2))],
          ),
          alignment: Alignment.center,
          child: StudySpotSvgIcons.getIcon(
            AppIconType.mapPin,
            size: isSelected ? 16 : 13,
            color: isSelected ? Colors.white : const Color(0xFF143D2B),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        border: Border(bottom: BorderSide(color: Color(0xFFD8DCD6))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              StudySpotSvgIcons.getIcon(AppIconType.mapPin, size: 18, color: const Color(0xFF143D2B)),
              const SizedBox(width: 8),
              const Text(
                'Peta Sebaran Ruang Belajar DIY',
                style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          InkWell(onTap: () => Navigator.pop(context), child: StudySpotSvgIcons.getIcon(AppIconType.x, size: 20)),
        ],
      ),
    );
  }

  Widget _buildCampusBadge() {
    return Positioned(
      top: 12,
      left: 16,
      child: GestureDetector(
        onTap: () => _mapController.move(_upnCenter, 13.5),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: const Color(0xFFD8DCD6)),
            boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 4, offset: Offset(0, 2))],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              StudySpotSvgIcons.getIcon(AppIconType.mapPin, size: 13, color: const Color(0xFF143D2B)),
              const SizedBox(width: 6),
              const Text(
                'Pusat: Kampus UPN Veteran Yogyakarta',
                style: TextStyle(fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF111412)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.80,
      decoration: const BoxDecoration(
        color: Color(0xFFF2F4F0),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: const MapOptions(
                    initialCenter: _upnCenter,
                    initialZoom: 13.0,
                    minZoom: 10.0,
                    maxZoom: 18.0,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.studyspot',
                    ),
                    MarkerLayer(
                      markers: [
                        _buildUpnMarker(),
                        ...widget.spots.map(_buildSpotMarker),
                      ],
                    ),
                  ],
                ),
                _buildCampusBadge(),
              ],
            ),
          ),
          if (_selectedSpot != null)
            MapSpotPreviewCard(spot: _selectedSpot!, onSelectSpot: widget.onSelectSpot),
        ],
      ),
    );
  }
}
