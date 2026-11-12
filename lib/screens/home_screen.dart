import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/bookmark_spot.dart';
import '../../models/spot_model.dart';
import '../../models/user_model.dart';
import '../../services/api_service.dart';
import '../../services/session_service.dart';
import '../../widgets/cards/spot_card.dart';
import '../../widgets/feedback/feedback_state_card.dart';
import '../../widgets/icons/studyspot_svg_icons.dart';
import '../../widgets/inputs/app_text_field.dart';
import '../../widgets/inputs/filter_chip_item.dart';
import '../../widgets/navigation/top_app_bar.dart';
import 'add_spot_screen.dart';
import 'detail_screen.dart';

class _HomeColors {
  static const Color canvas = Color(0xFFF2F4F0);
  static const Color textMuted = Color(0xFF8A918B);
}

class HomeScreen extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;

  const HomeScreen({super.key, this.onNavigateToTab});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Semua';
  List<SpotModel> _spots = [];
  bool _isLoading = true;
  UserModel? _user;
  late final Box<BookmarkSpot> _bookmarkBox;

  final List<String> _categories = ['Semua', 'Kafe', 'Coworking', 'Perpus'];

  @override
  void initState() {
    super.initState();
    _bookmarkBox = Hive.box<BookmarkSpot>('bookmarks');
    _loadUser();
    _fetchSpots();
  }

  Future<void> _loadUser() async {
    final user = await SessionService.getCurrentUser();
    if (mounted) setState(() => _user = user);
  }

  Future<void> _fetchSpots() async {
    setState(() => _isLoading = true);
    final spots = await ApiService.getSpots(
      category: _selectedCategory,
      search: _searchController.text.trim(),
    );
    if (mounted) {
      setState(() {
        _spots = spots;
        _isLoading = false;
      });
    }
  }

  void _onCategorySelected(String cat) {
    setState(() => _selectedCategory = cat);
    _fetchSpots();
  }

  void _toggleBookmark(SpotModel spot) {
    final existingIndex = _bookmarkBox.values.toList().indexWhere((b) => b.id == spot.id);
    if (existingIndex != -1) {
      _bookmarkBox.deleteAt(existingIndex);
    } else {
      final newBookmark = BookmarkSpot(
        id: spot.id,
        name: spot.name,
        category: spot.category,
        address: spot.address,
        area: spot.area,
        wifiSpeed: spot.wifiSpeed,
        powerOutlets: spot.powerOutlets,
        crowdStatus: spot.crowdStatus,
        studyNote: 'Kerjakan tugas di ${spot.name}.',
        savedAt: DateTime.now(),
        latitude: spot.latitude,
        longitude: spot.longitude,
        rating: spot.rating,
      );
      _bookmarkBox.add(newBookmark);
    }
    setState(() {});
  }

  bool _isBookmarked(int spotId) {
    return _bookmarkBox.values.any((b) => b.id == spotId);
  }

  @override
  Widget build(BuildContext context) {
    final userName = _user?.name ?? "Rafi'i Maulana";
    final userProdi = _user?.prodi ?? 'Sistem Informasi';

    return Scaffold(
      backgroundColor: _HomeColors.canvas,
      appBar: TopAppBar(
        variant: TopAppBarVariant.homeHeader,
        title: 'Halo, $userName',
        subtitle: '$userProdi • UPN Veteran Yogyakarta',
        onActionAdd: () async {
          final res = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddSpotScreen()),
          );
          if (res == true) _fetchSpots();
        },
      ),
      body: RefreshIndicator(
        onRefresh: _fetchSpots,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            AppTextField(
              controller: _searchController,
              hint: 'Cari nama kafe, Seturan, Condongcatur...',
              prefixIcon: AppIconType.search,
              suffixIcon: _searchController.text.isNotEmpty
                  ? InkWell(
                      onTap: () {
                        _searchController.clear();
                        _fetchSpots();
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: StudySpotSvgIcons.getIcon(
                          AppIconType.x,
                          size: 16,
                          color: _HomeColors.textMuted,
                        ),
                      ),
                    )
                  : null,
              onChanged: (_) => _fetchSpots(),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _categories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChipItem(
                      label: cat,
                      isSelected: _selectedCategory == cat,
                      onTap: () => _onCategorySelected(cat),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            else if (_spots.isEmpty)
              FeedbackStateCard(
                type: FeedbackType.emptySearch,
                onAction: () {
                  _searchController.clear();
                  _selectedCategory = 'Semua';
                  _fetchSpots();
                },
              )
            else
              ..._spots.map((spot) {
                return SpotCard(
                  spot: spot,
                  isBookmarked: _isBookmarked(spot.id),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => DetailScreen(spotId: spot.id),
                      ),
                    );
                    _fetchSpots();
                  },
                  onBookmarkToggle: () => _toggleBookmark(spot),
                );
              }),
          ],
        ),
      ),
    );
  }
}
