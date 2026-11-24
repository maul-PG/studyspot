import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/spot_model.dart';
import '../../services/api_service.dart';
import '../../services/location_service.dart';
import '../../services/notification_service.dart';
import '../../services/speed_test_service.dart';
import '../../widgets/icons/studyspot_svg_icons.dart';
import '../../widgets/inputs/app_button.dart';
import '../../widgets/inputs/app_text_field.dart';
import '../../widgets/inputs/filter_chip_item.dart';
import '../../widgets/inputs/multi_image_picker_field.dart';
import '../../widgets/navigation/top_app_bar.dart';

class _AddSpotColors {
  static const Color canvas = Color(0xFFF2F4F0);
  static const Color border = Color(0xFFD8DCD6);
  static const Color tagBg = Color(0xFFF8F9F7);
  static const Color tagText = Color(0xFF525954);
}

class AddSpotScreen extends StatefulWidget {
  const AddSpotScreen({super.key});
  @override
  State<AddSpotScreen> createState() => _AddSpotScreenState();
}

class _AddSpotScreenState extends State<AddSpotScreen> {
  final _name = TextEditingController(text: 'Antologi Collaboractive Space');
  final _address = TextEditingController(text: 'Jl. Tawangsari Gg. Gayamsari II No.9B, Caturtunggal');
  final _lat = TextEditingController(text: '-7.77123');
  final _lng = TextEditingController(text: '110.38914');
  final _wifi = TextEditingController(text: '85 Mbps (Terverifikasi)');
  final _outlets = TextEditingController(text: 'Tiap Meja');
  final List<XFile> _images = [];
  String _cat = 'Coworking';
  bool _loadingGps = false, _loadingSpeed = false, _submitting = false;

  Future<void> _handleGps() async {
    setState(() => _loadingGps = true);
    final pos = await LocationService.getCurrentPosition();
    _lat.text = (pos?.latitude ?? -7.75982).toStringAsFixed(5);
    _lng.text = (pos?.longitude ?? 110.40915).toStringAsFixed(5);
    setState(() => _loadingGps = false);
  }

  Future<void> _handleSpeedTest() async {
    setState(() => _loadingSpeed = true);
    final s = await SpeedTestService.measureSpeed();
    _wifi.text = '$s (Terverifikasi)';
    setState(() => _loadingSpeed = false);
  }

  Future<void> _handleSave() async {
    final name = _name.text.trim();
    if (name.isEmpty) return;
    setState(() => _submitting = true);
    String imgUrl = '/public/spots/spot_59.webp';
    if (_images.isNotEmpty) {
      final uploaded = await ApiService.uploadPhotos(_images);
      if (uploaded.isNotEmpty) imgUrl = uploaded.join(',');
    }
    final spot = SpotModel(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      name: name, category: _cat, address: _address.text.trim(),
      area: 'Caturtunggal',
      latitude: double.tryParse(_lat.text) ?? -7.77123,
      longitude: double.tryParse(_lng.text) ?? 110.38914,
      wifiSpeed: _wifi.text.trim(), powerOutlets: _outlets.text.trim(),
      imageUrl: imgUrl,
    );
    await ApiService.addSpot(spot);
    await NotificationService.showInstantNotification(
      id: 201, title: 'Tempat Baru Ditambahkan',
      body: '$name berhasil diajukan dan masuk ke direktori StudySpot!',
    );
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _AddSpotColors.canvas,
      appBar: TopAppBar(
        variant: TopAppBarVariant.standardBack,
        title: 'Tambah Rekomendasi Tempat',
        trailingBadge: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _AddSpotColors.tagBg, borderRadius: BorderRadius.circular(4),
            border: Border.all(color: _AddSpotColors.border),
          ),
          child: const Text('POST API', style: TextStyle(fontFamily: 'Inter', fontSize: 11, fontWeight: FontWeight.w600, color: _AddSpotColors.tagText)),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppTextField(label: 'Nama Tempat', controller: _name),
            const SizedBox(height: 14),
            const Text('Kategori Ruang', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 14, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Row(
              children: ['Kafe', 'Coworking', 'Perpustakaan'].map((c) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChipItem(label: c, isSelected: _cat == c, onTap: () => setState(() => _cat = c)),
              )).toList(),
            ),
            const SizedBox(height: 14),
            AppTextField(label: 'Alamat Lengkap', controller: _address),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: AppTextField(label: 'Latitude', controller: _lat)),
                const SizedBox(width: 10),
                Expanded(child: AppTextField(label: 'Longitude', controller: _lng)),
              ],
            ),
            const SizedBox(height: 10),
            AppButton(
              text: _loadingGps ? 'Mengambil GPS...' : 'Ambil Koordinat GPS',
              variant: AppButtonVariant.outlined, icon: AppIconType.mapPin,
              isLoading: _loadingGps, onPressed: _handleGps,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: AppTextField(label: 'Kecepatan Wi-Fi', controller: _wifi, isReadOnly: true)),
                const SizedBox(width: 10),
                Expanded(child: AppTextField(label: 'Info Stopkontak', controller: _outlets)),
              ],
            ),
            const SizedBox(height: 10),
            InkWell(
              onTap: _loadingSpeed ? null : _handleSpeedTest,
              borderRadius: BorderRadius.circular(8),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F0EB),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF143D2B)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_loadingSpeed)
                      const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    else
                      StudySpotSvgIcons.getIcon(AppIconType.wifi, size: 18, color: const Color(0xFF143D2B)),
                    const SizedBox(width: 8),
                    const Text('Uji Kecepatan Wi-Fi Otomatis', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 13.5, fontWeight: FontWeight.w600, color: Color(0xFF143D2B))),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            MultiImagePickerField(
              images: _images,
              onImagesChanged: (imgs) => setState(() {
                _images.clear();
                _images.addAll(imgs);
              }),
            ),
            const SizedBox(height: 24),
            AppButton(text: 'Simpan Tempat', isLoading: _submitting, onPressed: _handleSave),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
