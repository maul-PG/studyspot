import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/bookmark_spot.dart';
import '../../widgets/cards/bookmark_note_card.dart';
import '../../widgets/icons/studyspot_svg_icons.dart';
import '../../widgets/modals/confirmation_modal.dart';
import '../../widgets/modals/edit_bookmark_bottom_sheet.dart';
import 'detail_screen.dart';

class _BookmarkColors {
  static const Color canvas = Color(0xFFF2F4F0);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
  static const Color tagBg = Color(0xFFE3F2E9);
  static const Color tagBorder = Color(0xFFA8D5BC);
  static const Color tagText = Color(0xFF155E38);
}

class BookmarkScreen extends StatefulWidget {
  const BookmarkScreen({super.key});

  @override
  State<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends State<BookmarkScreen> {
  late final Box<BookmarkSpot> _box;

  @override
  void initState() {
    super.initState();
    _box = Hive.box<BookmarkSpot>('bookmarks');
    _ensureInitialSamples();
  }

  void _ensureInitialSamples() {
    if (_box.isEmpty) {
      _box.add(BookmarkSpot(
        id: 1,
        name: 'Ekologi Desk & Coffee',
        category: 'Coworking',
        address: 'Jl. Pandean Sari Blok IV No.10A, Condongcatur',
        area: 'Condongcatur',
        wifiSpeed: '85 Mbps',
        powerOutlets: 'Tiap Meja',
        crowdStatus: 'Sepi',
        studyNote: 'Kerjakan laporan akhir Praktikum Pemrograman Mobile Bab 1-4 bareng Juan.',
        savedAt: DateTime.now(),
        latitude: -7.75982,
        longitude: 110.40915,
        rating: 4.9,
      ));
      _box.add(BookmarkSpot(
        id: 2,
        name: 'Perpustakaan Pusat UPN Veteran',
        category: 'Perpus',
        address: 'Jl. SWK 104 Ringroad Utara, Condongcatur',
        area: 'Ringroad Utara',
        wifiSpeed: '120 Mbps',
        powerOutlets: 'Lantai 2',
        crowdStatus: 'Sedang',
        studyNote: 'Mencari buku referensi rekayasa perangkat lunak untuk bab teori skripsi.',
        savedAt: DateTime.now(),
        latitude: -7.76180,
        longitude: 110.40820,
        rating: 4.8,
      ));
    }
  }

  void _onEditNote(int index, BookmarkSpot bookmark) {
    EditBookmarkBottomSheet.show(
      context,
      bookmark: bookmark,
      onSaveNote: (newNote) {
        final updated = bookmark.copyWith(studyNote: newNote);
        _box.putAt(index, updated);
      },
    );
  }

  void _onDeleteBookmark(int index, BookmarkSpot bookmark) {
    ConfirmationModal.show(
      context,
      type: ConfirmationType.deleteBookmark,
      itemName: bookmark.name,
      onConfirm: () {
        _box.deleteAt(index);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _BookmarkColors.canvas,
      body: SafeArea(
        child: ValueListenableBuilder<Box<BookmarkSpot>>(
          valueListenable: _box.listenable(),
          builder: (context, box, _) {
            final bookmarks = box.values.toList();

            return ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Favorit & Catatan Offline',
                      style: TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: _BookmarkColors.textPrimary,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: _BookmarkColors.tagBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: _BookmarkColors.tagBorder),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          StudySpotSvgIcons.getIcon(
                            AppIconType.bookmark,
                            size: 14,
                            color: _BookmarkColors.tagText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${bookmarks.length} di Hive',
                            style: const TextStyle(
                              fontFamily: 'Inter',
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _BookmarkColors.tagText,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _BookmarkColors.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _BookmarkColors.border),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StudySpotSvgIcons.getIcon(
                        AppIconType.alertCircle,
                        size: 18,
                        color: _BookmarkColors.textSecondary,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Data di halaman ini dirender menggunakan ValueListenableBuilder dari Hive Box lokal dan tetap aktif tanpa internet.',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontSize: 12,
                            color: _BookmarkColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                if (bookmarks.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(32),
                    alignment: Alignment.center,
                    child: const Text(
                      'Belum ada tempat favorit tersimpan di Hive.',
                      style: TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 13,
                        color: _BookmarkColors.textSecondary,
                      ),
                    ),
                  )
                else
                  ...List.generate(bookmarks.length, (index) {
                    final item = bookmarks[index];
                    return BookmarkNoteCard(
                      bookmark: item,
                      onEdit: () => _onEditNote(index, item),
                      onDelete: () => _onDeleteBookmark(index, item),
                      onOpenDetail: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailScreen(spotId: item.id),
                          ),
                        );
                      },
                    );
                  }),
              ],
            );
          },
        ),
      ),
    );
  }
}
