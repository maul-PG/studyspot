import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../icons/studyspot_svg_icons.dart';

class _PickerColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color primary = Color(0xFF143D2B);
  static const Color textSecondary = Color(0xFF525954);
  static const Color deleteBg = Color(0xFFD32F2F);
}

class MultiImagePickerField extends StatelessWidget {
  final List<XFile> images;
  final ValueChanged<List<XFile>> onImagesChanged;
  final int maxImages;

  const MultiImagePickerField({
    super.key,
    required this.images,
    required this.onImagesChanged,
    this.maxImages = 5,
  });

  Future<void> _pickFromSource(BuildContext context, ImageSource source) async {
    Navigator.pop(context);
    final picker = ImagePicker();
    final remaining = maxImages - images.length;
    if (remaining <= 0) return;

    if (source == ImageSource.camera) {
      final photo = await picker.pickImage(source: source, imageQuality: 85, maxWidth: 1080);
      if (photo != null) onImagesChanged([...images, photo]);
    } else {
      final photos = await picker.pickMultiImage(imageQuality: 85, maxWidth: 1080, limit: remaining);
      if (photos.isNotEmpty) {
        final toAdd = photos.take(remaining).toList();
        onImagesChanged([...images, ...toAdd]);
      }
    }
  }

  void _showSourceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Pilih Sumber Foto', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: const Color(0xFFE7F0EB), borderRadius: BorderRadius.circular(8)),
                  child: Center(child: StudySpotSvgIcons.getIcon(AppIconType.camera, color: _PickerColors.primary, size: 20)),
                ),
                title: const Text('Ambil dari Kamera', style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: const Text('Buka kamera dan ambil foto baru', style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: _PickerColors.textSecondary)),
                onTap: () => _pickFromSource(context, ImageSource.camera),
              ),
              const Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(color: const Color(0xFFE7F0EB), borderRadius: BorderRadius.circular(8)),
                  child: Center(child: StudySpotSvgIcons.getIcon(AppIconType.image, color: _PickerColors.primary, size: 20)),
                ),
                title: const Text('Pilih dari Galeri', style: TextStyle(fontFamily: 'Inter', fontSize: 14, fontWeight: FontWeight.w600)),
                subtitle: const Text('Pilih foto dari penyimpanan perangkat', style: TextStyle(fontFamily: 'Inter', fontSize: 12, color: _PickerColors.textSecondary)),
                onTap: () => _pickFromSource(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail(XFile file, int index) {
    return Container(
      width: 88, height: 88,
      margin: const EdgeInsets.only(right: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _PickerColors.border),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: kIsWeb
                  ? Image.network(file.path, fit: BoxFit.cover)
                  : Image.file(File(file.path), fit: BoxFit.cover),
            ),
          ),
          Positioned(
            top: 4, right: 4,
            child: GestureDetector(
              onTap: () {
                final updated = List<XFile>.from(images)..removeAt(index);
                onImagesChanged(updated);
              },
              child: Container(
                width: 22, height: 22,
                decoration: const BoxDecoration(color: _PickerColors.deleteBg, shape: BoxShape.circle),
                child: Center(child: StudySpotSvgIcons.getIcon(AppIconType.x, color: Colors.white, size: 12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddButton(BuildContext context) {
    return InkWell(
      onTap: () => _showSourceSheet(context),
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 88, height: 88,
        decoration: BoxDecoration(
          color: _PickerColors.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _PickerColors.primary, width: 1.2),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            StudySpotSvgIcons.getIcon(AppIconType.plus, color: _PickerColors.primary, size: 22),
            const SizedBox(height: 4),
            const Text('Tambah', style: TextStyle(fontFamily: 'Inter', fontSize: 11.5, fontWeight: FontWeight.w600, color: _PickerColors.primary)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Foto Tempat', style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontSize: 14, fontWeight: FontWeight.w600)),
            Text('${images.length}/$maxImages Foto', style: const TextStyle(fontFamily: 'Inter', fontSize: 12, color: _PickerColors.textSecondary, fontWeight: FontWeight.w500)),
          ],
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 88,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              ...images.asMap().entries.map((e) => _buildThumbnail(e.value, e.key)),
              if (images.length < maxImages) _buildAddButton(context),
            ],
          ),
        ),
      ],
    );
  }
}
