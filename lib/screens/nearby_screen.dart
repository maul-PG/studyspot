import 'package:flutter/material.dart';
import '../../models/spot_model.dart';
import '../../services/api_service.dart';
import '../../services/location_service.dart';
import '../../widgets/badges/spec_tag.dart';
import '../../widgets/feedback/feedback_state_card.dart';
import '../../widgets/icons/studyspot_svg_icons.dart';
import '../../widgets/inputs/app_button.dart';
import '../../widgets/inputs/filter_chip_item.dart';
import 'detail_screen.dart';

class _NearbyColors {
  static const Color canvas = Color(0xFFF2F4F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color highlightBorder = Color(0xFF143D2B);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class NearbyScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;
  const NearbyScreen({super.key, this.onNavigateToTab});

  @override
  State<NearbyScreen> createState() => _NearbyScreenState();
}

class _NearbyScreenState extends State<NearbyScreen> {
  double _userLat = LocationService.upnLat;
  double _userLng = LocationService.upnLng;
  double _accuracy = 4.0;
  String _currentZone = 'Condongcatur';
  final bool _isGpsError = false;
  bool _isLoading = false;
  String _selectedRadius = '< 500m Dekat';
  List<SpotModel> _nearbySpots = [];

  @override
  void initState() {
    super.initState();
    _currentZone = LocationService.resolveZoneName(_userLat, _userLng);
    _refreshLocation();
  }

  Future<void> _refreshLocation() async {
    setState(() => _isLoading = true);
    final allSpots = await ApiService.getSpots();
    for (var spot in allSpots) {
      spot.distanceMeters = LocationService.calculateDistanceMeters(
        startLatitude: _userLat, startLongitude: _userLng,
        endLatitude: spot.latitude, endLongitude: spot.longitude,
      );
    }
    allSpots.sort((a, b) => (a.distanceMeters ?? 0).compareTo(b.distanceMeters ?? 0));
    _currentZone = LocationService.resolveZoneName(_userLat, _userLng);
    if (mounted) setState(() { _nearbySpots = allSpots; _isLoading = false; });

    try {
      final pos = await LocationService.getCurrentPosition();
      if (pos != null && mounted) {
        _userLat = pos.latitude;
        _userLng = pos.longitude;
        _accuracy = pos.accuracy > 0 ? pos.accuracy : 4.0;
        _currentZone = LocationService.resolveZoneName(_userLat, _userLng);
        for (var s in _nearbySpots) {
          s.distanceMeters = LocationService.calculateDistanceMeters(
            startLatitude: _userLat, startLongitude: _userLng,
            endLatitude: s.latitude, endLongitude: s.longitude,
          );
        }
        _nearbySpots.sort((a, b) => (a.distanceMeters ?? 0).compareTo(b.distanceMeters ?? 0));
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Lokasi GPS diperbarui: $_currentZone (±${_accuracy.round()}m)'),
            duration: const Duration(seconds: 2),
            backgroundColor: const Color(0xFF143D2B),
          ),
        );
      }
    } catch (_) {}
  }

  List<SpotModel> _getFilteredSpots() {
    if (_selectedRadius == '< 500m Dekat') {
      return _nearbySpots.where((s) => (s.distanceMeters ?? 0) <= 500).toList();
    }
    if (_selectedRadius == '500m - 2 km') {
      return _nearbySpots.where((s) => (s.distanceMeters ?? 0) > 500 && (s.distanceMeters ?? 0) <= 2000).toList();
    }
    return _nearbySpots;
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _getFilteredSpots();

    return Scaffold(
      backgroundColor: _NearbyColors.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          children: [
            const Text('Lokasi Terdekat (LBS)',
              style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 20, fontWeight: FontWeight.w700, color: _NearbyColors.textPrimary)),
            const SizedBox(height: 3),
            const Text('Radius Sensor & Perhitungan Haversine • Modul VII',
              style: TextStyle(fontFamily: 'Inter', fontSize: 12.5, color: _NearbyColors.textSecondary)),
            const SizedBox(height: 14),
            if (_isGpsError)
              FeedbackStateCard(type: FeedbackType.gpsPermissionError, onAction: _refreshLocation)
            else
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: _NearbyColors.surface, borderRadius: BorderRadius.circular(12), border: Border.all(color: _NearbyColors.border)),
                child: Column(
                  children: [
                    Row(
                      children: [
                        StudySpotSvgIcons.getIcon(AppIconType.mapPin, size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text('Posisi: ${_userLat.toStringAsFixed(5)}, ${_userLng.toStringAsFixed(5)} ($_currentZone • ±${_accuracy.round()}m)',
                            style: const TextStyle(fontFamily: 'Inter', fontSize: 12.5, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    AppButton(text: _isLoading ? 'Memperbarui...' : 'Perbarui Lokasi GPS', isLoading: _isLoading, onPressed: _refreshLocation),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['Semua Jarak', '< 500m Dekat', '500m - 2 km'].map((r) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChipItem(label: r, isSelected: _selectedRadius == r, onTap: () => setState(() => _selectedRadius = r)),
                )).toList(),
              ),
            ),
            const SizedBox(height: 14),
            ...filtered.map((spot) {
              final isUnder500 = (spot.distanceMeters ?? 0) <= 500;
              final distStr = LocationService.formatDistance(spot.distanceMeters ?? 180);
              final statusColor = spot.crowdStatus == 'Sepi'
                  ? const Color(0xFF155E38)
                  : (spot.crowdStatus == 'Sedang' ? const Color(0xFF8C4700) : const Color(0xFFA62115));

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _NearbyColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: isUnder500 ? _NearbyColors.highlightBorder : _NearbyColors.border, width: isUnder500 ? 1.5 : 1.0),
                ),
                child: InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(spotId: spot.id))),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(child: Text(spot.name, style: const TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16, fontWeight: FontWeight.w700))),
                          SpecTag(label: '$distStr • ${isUnder500 ? "Dekat Kamu" : "Dekat"}', icon: AppIconType.mapPin, isNearbyHighlight: isUnder500),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(spot.address, style: const TextStyle(fontFamily: 'Inter', fontSize: 12.5, color: _NearbyColors.textSecondary)),
                      const SizedBox(height: 8),
                      Text('Status: ${spot.crowdStatus}  •  Wi-Fi ${spot.wifiSpeed}',
                        style: TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, color: statusColor)),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
