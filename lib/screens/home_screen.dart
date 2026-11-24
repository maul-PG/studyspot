import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/bookmark_spot.dart';
import '../../models/spot_model.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../widgets/cards/spot_card.dart';
import '../../widgets/feedback/feedback_state_card.dart';
import '../../widgets/home/back_to_top_button.dart';
import '../../widgets/home/home_area_tabs.dart';
import '../../widgets/home/home_hero_carousel.dart';
import '../../widgets/home/home_smart_filters.dart';
import '../../widgets/home/interactive_map_sheet.dart';
import '../../widgets/home/random_spot_dialog.dart';
import '../../widgets/icons/studyspot_svg_icons.dart';
import '../../widgets/inputs/app_text_field.dart';
import '../../widgets/navigation/top_app_bar.dart';
import 'add_spot_screen.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;
  const HomeScreen({super.key, this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();
  List<SpotModel> _spots = [];
  bool _isLoading = true, _showBackToTop = false;
  String? _smartFilter;
  String _selectedArea = 'Semua';
  UserModel? _user;
  late final Box<BookmarkSpot> _bookmarkBox;

  @override
  void initState() {
    super.initState();
    _bookmarkBox = Hive.box<BookmarkSpot>('bookmarks');
    _scrollCtrl.addListener(() {
      final show = _scrollCtrl.offset > 280;
      if (show != _showBackToTop) setState(() => _showBackToTop = show);
    });
    _loadInitialData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final user = await SessionService.getCurrentUser();
    final spots = await ApiService.getSpots();
    if (mounted) setState(() { _user = user; _spots = spots; _isLoading = false; });
  }

  List<SpotModel> _getFiltered() {
    final q = _searchCtrl.text.trim().toLowerCase();
    return _spots.where((s) {
      if (q.isNotEmpty && !s.name.toLowerCase().contains(q) && !s.address.toLowerCase().contains(q)) return false;
      if (_selectedArea != 'Semua') {
        final target = _selectedArea.toLowerCase();
        final spotArea = s.area.toLowerCase();
        final match = spotArea.contains(target) || target.contains(spotArea) ||
            (target.contains('seturan') && (spotArea.contains('seturan') || spotArea.contains('babarsari')));
        if (!match) return false;
      }
      if (_smartFilter == 'sepi' && s.crowdStatus.toLowerCase() != 'sepi') return false;
      if (_smartFilter == 'colokan' && !s.powerOutlets.toLowerCase().contains('meja')) return false;
      if (_smartFilter == 'wifi' && !(s.wifiSpeed.contains('8') || s.wifiSpeed.contains('10') || s.wifiSpeed.contains('50'))) return false;
      if (_smartFilter == '24jam' && !s.openingHours.toLowerCase().contains('24')) return false;
      return true;
    }).toList();
  }

  void _openDetail(int id) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(spotId: id)));
    _loadInitialData();
  }

  void _toggleBookmark(SpotModel spot) {
    final idx = _bookmarkBox.values.toList().indexWhere((b) => b.id == spot.id);
    if (idx != -1) {
      _bookmarkBox.deleteAt(idx);
    } else {
      _bookmarkBox.add(BookmarkSpot(
        id: spot.id, name: spot.name, category: spot.category, address: spot.address,
        area: spot.area, wifiSpeed: spot.wifiSpeed, powerOutlets: spot.powerOutlets,
        crowdStatus: spot.crowdStatus, studyNote: 'Tugas di ${spot.name}', savedAt: DateTime.now(),
        latitude: spot.latitude, longitude: spot.longitude, rating: spot.rating,
      ));
    }
    setState(() {});
  }

  Widget _buildActionRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => RandomSpotDialog.show(context, _spots, _openDetail),
              icon: StudySpotSvgIcons.getIcon(AppIconType.compass, size: 16, color: const Color(0xFF143D2B)),
              label: const Text('Pilihkan Tempat', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF143D2B))),
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white, side: const BorderSide(color: Color(0xFF143D2B)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
            ),
          ),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: () => InteractiveMapSheet.show(context, _spots, _openDetail),
            icon: StudySpotSvgIcons.getIcon(AppIconType.mapPin, size: 16, color: const Color(0xFF111412)),
            label: const Text('Peta', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF111412))),
            style: OutlinedButton.styleFrom(
              backgroundColor: Colors.white, side: const BorderSide(color: Color(0xFFD8DCD6)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _getFiltered();
    final user = _user ?? SessionService.defaultUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F0),
      floatingActionButton: BackToTopButton(isVisible: _showBackToTop, scrollController: _scrollCtrl),
      appBar: TopAppBar(
        variant: TopAppBarVariant.homeHeader,
        title: 'Halo, ${user.name}',
        subtitle: '${user.prodi} • UPN Veteran Yogyakarta',
        onActionAdd: () async {
          final res = await Navigator.push(context, MaterialPageRoute(builder: (_) => const AddSpotScreen()));
          if (res == true) _loadInitialData();
        },
      ),
      body: RefreshIndicator(
        onRefresh: _loadInitialData,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(strokeWidth: 2))
            : ListView.builder(
                controller: _scrollCtrl,
                itemCount: filtered.isEmpty ? 6 : filtered.length + 5,
                itemBuilder: (context, i) {
                  if (i == 0) return Padding(padding: const EdgeInsets.fromLTRB(16, 6, 16, 10), child: AppTextField(controller: _searchCtrl, hint: 'Cari kafe, Seturan, Condongcatur...', prefixIcon: AppIconType.search, onChanged: (_) => setState(() {})));
                  if (i == 1) return Padding(padding: const EdgeInsets.only(bottom: 12), child: _buildActionRow());
                  if (i == 2) return Padding(padding: const EdgeInsets.only(bottom: 12), child: HomeHeroCarousel(spots: _spots, onSelectSpot: _openDetail));
                  if (i == 3) return Padding(padding: const EdgeInsets.only(bottom: 8), child: HomeSmartFilters(activeFilter: _smartFilter, onFilterSelected: (f) => setState(() => _smartFilter = f)));
                  if (i == 4) return Padding(padding: const EdgeInsets.only(bottom: 12), child: HomeAreaTabs(selectedArea: _selectedArea, onAreaChanged: (a) => setState(() => _selectedArea = a)));
                  if (filtered.isEmpty) return FeedbackStateCard(type: FeedbackType.emptySearch, onAction: () => setState(() { _searchCtrl.clear(); _smartFilter = null; _selectedArea = 'Semua'; }));
                  final spot = filtered[i - 5];
                  return Padding(padding: const EdgeInsets.symmetric(horizontal: 16), child: SpotCard(spot: spot, isBookmarked: _bookmarkBox.values.any((b) => b.id == spot.id), onTap: () => _openDetail(spot.id), onBookmarkToggle: () => _toggleBookmark(spot)));
                },
              ),
      ),
    );
  }
}
