import 'package:flutter/material.dart';

class _InfoColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class DetailInfoCard extends StatelessWidget {
  final String name;
  final String address;
  final double rating;
  final int reviewCount;

  const DetailInfoCard({
    super.key,
    required this.name,
    required this.address,
    required this.rating,
    required this.reviewCount,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _InfoColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _InfoColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            style: const TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _InfoColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '$address • $rating / 5.0 ($reviewCount Ulasan)',
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              color: _InfoColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
