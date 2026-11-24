import 'package:flutter/material.dart';
import '../../models/review_model.dart';

class _ReviewColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
  static const Color avatarBg = Color(0xFFF2F4F0);
  static const Color starAmber = Color(0xFF8C4700);
}

class StudentReviewCard extends StatelessWidget {
  final ReviewModel review;

  const StudentReviewCard({super.key, required this.review});

  String _getInitials(String name) {
    if (name.isEmpty) return 'M';
    final parts = name.trim().split(' ');
    if (parts.length > 1) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _ReviewColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _ReviewColors.border, width: 1.0),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: _ReviewColors.avatarBg,
                child: Text(
                  _getInitials(review.authorName),
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: _ReviewColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      review.authorName,
                      style: const TextStyle(
                        fontFamily: 'Plus Jakarta Sans',
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: _ReviewColors.textPrimary,
                      ),
                    ),
                    Text(
                      'NIM: ${review.authorNim} • ${review.timeAgo}',
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11,
                        color: _ReviewColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF3E2),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: const Color(0xFFFCD6A1)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, size: 12, color: _ReviewColors.starAmber),
                    const SizedBox(width: 3),
                    Text(
                      review.rating.toStringAsFixed(1),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _ReviewColors.starAmber,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            review.comment,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12.5,
              fontWeight: FontWeight.w400,
              color: _ReviewColors.textPrimary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
