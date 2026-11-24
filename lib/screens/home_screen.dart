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
import '../../widgets/home/home_action_row.dart';
import '../../widgets/home/home_hero_carousel.dart';
import '../../widgets/home/home_smart_filters.dart';
import '../../widgets/icons/studyspot_svg_icons.dart';
import '../../widgets/inputs/app_text_field.dart';
import '../../widgets/navigation/top_app_bar.dart';
import 'add_spot_screen.dart';
import 'detail_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;
  const HomeScreen({super.key, this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ScrollController _scrollCtrl = ScrollController();
  List<SpotModel> _spots = [];
  bool _isLoading = true, _showBackToTop = false;
  String? _smartFilter;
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
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    final user = await SessionService.getCurrentUser();
    final spots = await ApiService.getSpots();
    if (mounted) setState(() { _user = user; _spots = spots; _isLoading = false; });
  }

  List<SpotModel> _getFiltered() {
    return _spots.where((s) {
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

  void _openSearch() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => SearchScreen(allSpots: _spots)));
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

  Widget _buildSearchTrigger() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
      child: InkWell(
        onTap: _openSearch,
        borderRadius: BorderRadius.circular(10),
        child: IgnorePointer(
          child: AppTextField(
            hint: 'Cari kafe, Seturan, Condongcatur...',
            prefixIcon: AppIconType.search,
            isReadOnly: true,
          ),
        ),
      ),
    );
  }

  Widget _buildFeedHeader(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Jelajahi Semua Tempat', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF111412))),
          Text('$count tempat', style: const TextStyle(fontFamily: 'Inter', fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF525954))),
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
                  if (i == 0) return _buildSearchTrigger();
                  if (i == 1) return Padding(padding: const EdgeInsets.only(bottom: 12), child: HomeActionRow(spots: _spots, onSelectSpot: _openDetail));
                  if (i == 2) return Padding(padding: const EdgeInsets.only(bottom: 12), child: HomeHeroCarousel(spots: _spots, onSelectSpot: _openDetail));
                  if (i == 3) return Padding(padding: const EdgeInsets.only(bottom: 8), child: HomeSmartFilters(activeFilter: _smartFilter, onFilterSelected: (f) => setState(() => _smartFilter = f)));
                  if (i == 4) return _buildFeedHeader(filtered.length);
                  if (filtered.isEmpty) return FeedbackStateCard(type: FeedbackType.emptySearch, onAction: () => setState(() => _smartFilter = null));
                  final spot = filtered[i - 5];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SpotCard(
                      spot: spot,
                      isBookmarked: _bookmarkBox.values.any((b) => b.id == spot.id),
                      onTap: () => _openDetail(spot.id),
                      onBookmarkToggle: () => _toggleBookmark(spot),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
