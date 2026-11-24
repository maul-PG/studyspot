import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/bookmark_spot.dart';
import '../models/spot_model.dart';
import '../widgets/cards/spot_card.dart';
import '../widgets/feedback/feedback_state_card.dart';
import '../widgets/icons/studyspot_svg_icons.dart';
import '../widgets/search/area_filter_bottom_sheet.dart';
import '../widgets/search/search_suggestions_list.dart';
import 'detail_screen.dart';

class SearchScreen extends StatefulWidget {
  final List<SpotModel> allSpots;
  const SearchScreen({super.key, required this.allSpots});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  String _selectedArea = 'Semua';
  bool _submitted = false;
  late final Box<BookmarkSpot> _bookmarkBox;

  @override
  void initState() {
    super.initState();
    _bookmarkBox = Hive.box<BookmarkSpot>('bookmarks');
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  List<SpotModel> _getFilteredSpots() {
    final q = _searchCtrl.text.trim().toLowerCase();
    return widget.allSpots.where((s) {
      if (q.isNotEmpty && !s.name.toLowerCase().contains(q) &&
          !s.address.toLowerCase().contains(q) && !s.category.toLowerCase().contains(q)) {
        return false;
      }
      if (_selectedArea != 'Semua') {
        final target = _selectedArea.toLowerCase();
        final sArea = s.area.toLowerCase();
        if (!sArea.contains(target) && !target.contains(sArea)) return false;
      }
      return true;
    }).toList();
  }

  void _openDetail(int id) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(spotId: id)));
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

  Widget _buildFilterButton() {
    return InkWell(
      onTap: () => AreaFilterBottomSheet.show(
        context, currentArea: _selectedArea,
        onSelected: (a) => setState(() { _selectedArea = a; _submitted = true; }),
      ),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 44, padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: _selectedArea != 'Semua' ? const Color(0xFFE7F0EB) : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _selectedArea != 'Semua' ? const Color(0xFF143D2B) : const Color(0xFFD8DCD6), width: 1.2),
        ),
        child: Row(
          children: [
            StudySpotSvgIcons.getIcon(AppIconType.filter, size: 16, color: const Color(0xFF143D2B)),
            if (_selectedArea != 'Semua') ...[
              const SizedBox(width: 4),
              Text(_selectedArea.split(' ').first, style: const TextStyle(fontFamily: 'Inter', fontSize: 11.5, fontWeight: FontWeight.w700, color: Color(0xFF143D2B))),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool hasResults) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 12),
      child: Row(
        children: [
          IconButton(
            icon: StudySpotSvgIcons.getIcon(AppIconType.arrowLeft, size: 20, color: const Color(0xFF111412)),
            onPressed: () => Navigator.pop(context),
          ),
          Expanded(
            child: Container(
              height: 44, padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8F9F7),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFD8DCD6)),
              ),
              child: Row(
                children: [
                  StudySpotSvgIcons.getIcon(AppIconType.search, size: 18, color: const Color(0xFF8A918B)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtrl, focusNode: _focusNode, autofocus: true,
                      style: const TextStyle(fontFamily: 'Inter', fontSize: 13.5, color: Color(0xFF111412)),
                      decoration: const InputDecoration(
                        hintText: 'Cari kafe, Seturan, fasilitas...',
                        hintStyle: TextStyle(fontFamily: 'Inter', fontSize: 13, color: Color(0xFF8A918B)),
                        border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (_) => setState(() => _submitted = false),
                      onSubmitted: (_) => setState(() => _submitted = true),
                    ),
                  ),
                  if (_searchCtrl.text.isNotEmpty)
                    GestureDetector(
                      onTap: () => setState(() { _searchCtrl.clear(); _submitted = false; }),
                      child: StudySpotSvgIcons.getIcon(AppIconType.x, size: 16, color: const Color(0xFF8A918B)),
                    ),
                ],
              ),
            ),
          ),
          if (hasResults) ...[
            const SizedBox(width: 8),
            _buildFilterButton(),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final results = _getFilteredSpots();
    final hasResults = _searchCtrl.text.trim().isNotEmpty && results.isNotEmpty;
    final showSuggestions = !_submitted && (_searchCtrl.text.isEmpty || results.isEmpty || _focusNode.hasFocus);

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F0),
      body: SafeArea(
        child: Column(
          children: [
            _buildSearchBar(hasResults),
            Expanded(
              child: showSuggestions && _searchCtrl.text.trim().length < 2
                  ? SearchSuggestionsList(
                      query: _searchCtrl.text, allSpots: widget.allSpots,
                      onSelectSuggestion: (s) {
                        _searchCtrl.text = s;
                        _focusNode.unfocus();
                        setState(() => _submitted = true);
                      },
                    )
                  : results.isEmpty
                      ? FeedbackStateCard(type: FeedbackType.emptySearch, onAction: () => setState(() { _searchCtrl.clear(); _selectedArea = 'Semua'; }))
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: results.length,
                          itemBuilder: (context, i) {
                            final spot = results[i];
                            return SpotCard(
                              spot: spot,
                              isBookmarked: _bookmarkBox.values.any((b) => b.id == spot.id),
                              onTap: () => _openDetail(spot.id),
                              onBookmarkToggle: () => _toggleBookmark(spot),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
