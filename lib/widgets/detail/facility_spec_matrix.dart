import 'package:flutter/material.dart';
import '../../models/spot_model.dart';

class _MatrixColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class FacilitySpecMatrix extends StatelessWidget {
  final SpotModel spot;

  const FacilitySpecMatrix({super.key, required this.spot});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: _MatrixColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _MatrixColors.border, width: 1.0),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Spesifikasi Fasilitas Studio',
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: _MatrixColors.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          _buildRow('Kecepatan Wi-Fi', '${spot.wifiSpeed} Stabil'),
          _buildRow('Stopkontak', spot.powerOutlets),
          _buildRow('Tingkat Kebisingan', spot.noiseLevel),
          _buildRow('Fasilitas Musholla', spot.musholla),
          _buildRow('Tarif Parkir', spot.parkingFee),
          _buildRow('Jam Operasional', spot.openingHours, isLast: true),
        ],
      ),
    );
  }

  Widget _buildRow(String label, String value, {bool isLast = false}) {
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w400,
              color: _MatrixColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: _MatrixColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
