import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/bookmark_spot.dart';
import '../../models/review_model.dart';
import '../../models/spot_model.dart';
import '../../services/api_service.dart';
import '../../services/location_service.dart';
import '../../services/notification_service.dart';
import '../../services/share_service.dart';
import '../../services/speed_test_service.dart';
import '../../widgets/detail/crowd_report_selector.dart';
import '../../widgets/detail/date_time_reminder_box.dart';
import '../../widgets/detail/detail_hero_header.dart';
import '../../widgets/detail/detail_info_card.dart';
import '../../widgets/detail/facility_spec_matrix.dart';
import '../../widgets/detail/review_section_box.dart';
import '../../widgets/feedback/feedback_state_card.dart';
import '../../widgets/feedback/system_notification_banner.dart';
import '../../widgets/icons/studyspot_svg_icons.dart';
import '../../widgets/inputs/app_button.dart';
import '../../widgets/modals/share_spot_bottom_sheet.dart';
import '../../widgets/navigation/top_app_bar.dart';

class _DetailColors {
  static const Color canvas = Color(0xFFF2F4F0);
}

class DetailScreen extends StatefulWidget {
  final int spotId;

  const DetailScreen({super.key, required this.spotId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  SpotModel? _spot;
  bool _isLoading = true;
  late final Box<BookmarkSpot> _bookmarkBox;
  DateTime _reminderDateTime = DateTime.now().add(const Duration(hours: 2));
  bool _isSavingReminder = false;
  bool _isRetestingWifi = false;

  BannerNotificationType? _activeBannerType;
  String _bannerTitle = '';
  String _bannerBody = '';

  @override
  void initState() {
    super.initState();
    _bookmarkBox = Hive.box<BookmarkSpot>('bookmarks');
    _loadSpot();
  }

  Future<void> _loadSpot() async {
    final spot = await ApiService.getSpotById(widget.spotId);
    if (mounted) setState(() { _spot = spot; _isLoading = false; });
  }

  void _toggleBookmark() {
    if (_spot == null) return;
    final index = _bookmarkBox.values.toList().indexWhere((b) => b.id == _spot!.id);
    if (index != -1) {
      _bookmarkBox.deleteAt(index);
    } else {
      _bookmarkBox.add(BookmarkSpot(
        id: _spot!.id,
        name: _spot!.name,
        category: _spot!.category,
        address: _spot!.address,
        area: _spot!.area,
        wifiSpeed: _spot!.wifiSpeed,
        powerOutlets: _spot!.powerOutlets,
        crowdStatus: _spot!.crowdStatus,
        studyNote: 'Kerjakan target belajar di ${_spot!.name}.',
        savedAt: DateTime.now(),
        latitude: _spot!.latitude,
        longitude: _spot!.longitude,
        rating: _spot!.rating,
      ));
    }
    setState(() {});
  }

  Future<void> _handleCrowdUpdate(String newStatus) async {
    if (_spot == null) return;
    final isWithin = LocationService.isWithinRadius(
      userLat: LocationService.upnLat,
      userLng: LocationService.upnLng,
      spotLat: _spot!.latitude,
      spotLng: _spot!.longitude,
      radiusMeters: 150.0,
    );
    await ApiService.updateCrowdStatus(_spot!.id, newStatus);
    setState(() {
      _spot = _spot!.copyWith(crowdStatus: newStatus);
      _activeBannerType = BannerNotificationType.immediateCrowd;
      _bannerTitle = 'Status Keramaian Diperbarui • Sekarang';
      _bannerBody = isWithin
          ? 'Kondisi di ${_spot!.name} berhasil dicatat sebagai $newStatus (di lokasi).'
          : 'Kondisi di ${_spot!.name} berhasil dicatat sebagai $newStatus.';
    });
    await NotificationService.showInstantNotification(
      id: 301,
      title: 'Status Keramaian Diperbarui',
      body: 'Kondisi di ${_spot!.name} telah diperbarui menjadi $newStatus.',
    );
  }

  Future<void> _handleRetestSpeed() async {
    setState(() => _isRetestingWifi = true);
    final speed = await SpeedTestService.measureSpeed();
    if (mounted) {
      setState(() { _spot = _spot!.copyWith(wifiSpeed: speed); _isRetestingWifi = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        FeedbackStateCard.createSnackBar(message: 'Speed Wi-Fi berhasil diuji ulang: $speed'),
      );
    }
  }

  Future<void> _pickDateTime() async {
    final now = DateTime.now();
    final d = await showDatePicker(context: context, initialDate: _reminderDateTime, firstDate: now, lastDate: now.add(const Duration(days: 30)));
    if (d == null || !mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_reminderDateTime));
    if (t == null || !mounted) return;
    setState(() => _reminderDateTime = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  Future<void> _handleSaveReminder() async {
    if (_spot == null) return;
    setState(() => _isSavingReminder = true);
    await NotificationService.scheduleNotification(
      id: 401,
      title: 'Pengingat Nugas: ${_spot!.name}',
      body: 'Jadwal belajar Anda telah tiba. Waktunya nugas produktif!',
      scheduledDate: _reminderDateTime,
    );
    setState(() {
      _isSavingReminder = false;
      _activeBannerType = BannerNotificationType.scheduledReminder;
      _bannerTitle = 'Pengingat Nugas: ${_spot!.name}';
      _bannerBody = 'Jadwal belajar Anda disimpan untuk ${_reminderDateTime.hour}:${_reminderDateTime.minute.toString().padLeft(2, '0')} WIB.';
    });
  }

  Future<void> _handleSubmitReview(double rating, String comment) async {
    if (_spot == null) return;
    final newReview = ReviewModel(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      authorName: "Rafi'i Maulana",
      authorNim: '124240138',
      rating: rating,
      comment: comment,
      timeAgo: 'Baru saja',
    );
    await ApiService.addReview(_spot!.id, newReview);
    _loadSpot();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _spot == null) {
      return const Scaffold(backgroundColor: _DetailColors.canvas, body: Center(child: CircularProgressIndicator(strokeWidth: 2)));
    }
    final isBookmarked = _bookmarkBox.values.any((b) => b.id == _spot!.id);

    return Scaffold(
      backgroundColor: _DetailColors.canvas,
      appBar: TopAppBar(
        variant: TopAppBarVariant.detailActions,
        title: 'Rincian Tempat',
        isBookmarked: isBookmarked,
        onActionBookmark: _toggleBookmark,
        onActionShare: () => ShareSpotBottomSheet.show(context, spot: _spot!),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          children: [
            if (_activeBannerType != null)
              SystemNotificationBanner(
                type: _activeBannerType!,
                title: _bannerTitle,
                body: _bannerBody,
                onDismiss: () => setState(() => _activeBannerType = null),
              ),
            DetailHeroHeader(crowdStatus: _spot!.crowdStatus),
            const SizedBox(height: 12),
            DetailInfoCard(
              name: _spot!.name,
              address: _spot!.address,
              rating: _spot!.rating,
              reviewCount: _spot!.reviewCount,
            ),
            const SizedBox(height: 12),
            FacilitySpecMatrix(spot: _spot!),
            const SizedBox(height: 12),
            CrowdReportSelector(
              currentStatus: _spot!.crowdStatus,
              onStatusSelected: _handleCrowdUpdate,
              onRetestWifiSpeed: _handleRetestSpeed,
              isRetestingSpeed: _isRetestingWifi,
            ),
            const SizedBox(height: 12),
            DateTimeReminderBox(
              selectedDateTime: _reminderDateTime,
              onChangeDateTime: _pickDateTime,
              onSaveReminder: _handleSaveReminder,
              isSaving: _isSavingReminder,
            ),
            const SizedBox(height: 12),
            ReviewSectionBox(reviews: _spot!.reviews, onSubmitReview: _handleSubmitReview),
            const SizedBox(height: 16),
            AppButton(
              text: 'Mulai Navigasi ke Lokasi',
              icon: AppIconType.compass,
              onPressed: () => ShareService.openGoogleMaps(_spot!.latitude, _spot!.longitude),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
