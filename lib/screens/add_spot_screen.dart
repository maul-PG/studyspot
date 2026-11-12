import 'package:flutter/material.dart';
import '../../models/spot_model.dart';
import '../../services/api_service.dart';
import '../../services/location_service.dart';
import '../../services/notification_service.dart';
import '../../services/speed_test_service.dart';
import '../../widgets/icons/studyspot_svg_icons.dart';
import '../../widgets/inputs/app_button.dart';
import '../../widgets/inputs/app_text_field.dart';
import '../../widgets/inputs/filter_chip_item.dart';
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
  final TextEditingController _nameController =
      TextEditingController(text: 'Antologi Collaboractive Space');
  final TextEditingController _addressController = TextEditingController(
      text: 'Jl. Tawangsari Gg. Gayamsari II No.9B, Caturtunggal');
  final TextEditingController _latController =
      TextEditingController(text: '-7.77123');
  final TextEditingController _lngController =
      TextEditingController(text: '110.38914');
  final TextEditingController _wifiSpeedController =
      TextEditingController(text: '90 Mbps');
  final TextEditingController _powerOutletsController =
      TextEditingController(text: 'Tiap Meja');
  final TextEditingController _imageUrlController = TextEditingController(
      text: 'https://images.unsplash.com/photo-cafe-jogja');

  String _category = 'Coworking';
  bool _isLoadingGps = false;
  bool _isLoadingSpeed = false;
  bool _isSubmitting = false;

  Future<void> _handleGps() async {
    setState(() => _isLoadingGps = true);
    final pos = await LocationService.getCurrentPosition();
    if (pos != null) {
      _latController.text = pos.latitude.toStringAsFixed(5);
      _lngController.text = pos.longitude.toStringAsFixed(5);
    } else {
      _latController.text = '-7.75982';
      _lngController.text = '110.40915';
    }
    setState(() => _isLoadingGps = false);
  }

  Future<void> _handleSpeedTest() async {
    setState(() => _isLoadingSpeed = true);
    final speed = await SpeedTestService.measureSpeed();
    _wifiSpeedController.text = speed;
    setState(() => _isLoadingSpeed = false);
  }

  Future<void> _handleSave() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    setState(() => _isSubmitting = true);
    final newSpot = SpotModel(
      id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
      name: name,
      category: _category,
      address: _addressController.text.trim(),
      area: 'Caturtunggal',
      latitude: double.tryParse(_latController.text) ?? -7.77123,
      longitude: double.tryParse(_lngController.text) ?? 110.38914,
      wifiSpeed: _wifiSpeedController.text.trim(),
      powerOutlets: _powerOutletsController.text.trim(),
      imageUrl: _imageUrlController.text.trim(),
    );

    await ApiService.addSpot(newSpot);

    await NotificationService.showInstantNotification(
      id: 201,
      title: 'Tempat Baru Ditambahkan',
      body: '$name berhasil diajukan dan masuk ke direktori StudySpot!',
    );

    if (!mounted) return;
    Navigator.pop(context, true);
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
            color: _AddSpotColors.tagBg,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: _AddSpotColors.border),
          ),
          child: const Text(
            'POST API',
            style: TextStyle(
              fontFamily: 'Inter',
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: _AddSpotColors.tagText,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppTextField(
              label: 'Nama Tempat',
              controller: _nameController,
            ),
            const SizedBox(height: 14),
            const Text(
              'Kategori Ruang',
              style: TextStyle(
                fontFamily: 'Plus Jakarta Sans',
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: ['Kafe', 'Coworking', 'Perpustakaan'].map((c) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChipItem(
                    label: c,
                    isSelected: _category == c,
                    onTap: () => setState(() => _category = c),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'Alamat Lengkap',
              controller: _addressController,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Latitude',
                    controller: _latController,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    label: 'Longitude',
                    controller: _lngController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppButton(
              text: _isLoadingGps ? 'Mengambil GPS...' : 'Ambil Koordinat GPS',
              variant: AppButtonVariant.outlined,
              icon: AppIconType.mapPin,
              isLoading: _isLoadingGps,
              onPressed: _handleGps,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    label: 'Kecepatan Wi-Fi',
                    controller: _wifiSpeedController,
                    isReadOnly: true,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AppTextField(
                    label: 'Info Stopkontak',
                    controller: _powerOutletsController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            AppButton(
              text: _isLoadingSpeed ? 'Mengukur Speed...' : 'Uji Kecepatan Wi-Fi Otomatis',
              variant: AppButtonVariant.outlined,
              icon: AppIconType.wifi,
              isLoading: _isLoadingSpeed,
              onPressed: _handleSpeedTest,
            ),
            const SizedBox(height: 14),
            AppTextField(
              label: 'URL Foto Tempat',
              controller: _imageUrlController,
            ),
            const SizedBox(height: 24),
            AppButton(
              text: 'Simpan Tempat',
              isLoading: _isSubmitting,
              onPressed: _handleSave,
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
