import 'package:flutter/material.dart';
import '../../models/review_model.dart';
import '../cards/student_review_card.dart';
import '../inputs/app_button.dart';
import '../inputs/app_text_field.dart';

class _ReviewBoxColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFD8DCD6);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textSecondary = Color(0xFF525954);
}

class ReviewSectionBox extends StatefulWidget {
  final List<ReviewModel> reviews;
  final Future<void> Function(double rating, String comment) onSubmitReview;

  const ReviewSectionBox({
    super.key,
    required this.reviews,
    required this.onSubmitReview,
  });

  @override
  State<ReviewSectionBox> createState() => _ReviewSectionBoxState();
}

class _ReviewSectionBoxState extends State<ReviewSectionBox> {
  final TextEditingController _commentController = TextEditingController();
  double _selectedRating = 5.0;
  bool _isSubmitting = false;
  bool _isExpanded = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _handlePost() async {
    if (_isSubmitting) return;
    final comment = _commentController.text.trim();
    if (comment.isEmpty) return;

    setState(() => _isSubmitting = true);
    await widget.onSubmitReview(_selectedRating, comment);
    _commentController.clear();
    if (mounted) setState(() { _isSubmitting = false; _isExpanded = true; });
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.reviews.length;
    final visibleReviews = _isExpanded || total <= 2
        ? widget.reviews
        : widget.reviews.take(2).toList();
    return Container(
      decoration: BoxDecoration(
        color: _ReviewBoxColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _ReviewBoxColors.border, width: 1.0),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ulasan Mahasiswa',
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: _ReviewBoxColors.textPrimary,
                ),
              ),
              Text(
                '${widget.reviews.length} Ulasan',
                style: const TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: _ReviewBoxColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Text(
                'Beri Nilai:',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _ReviewBoxColors.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              Row(
                children: List.generate(5, (index) {
                  final starVal = index + 1.0;
                  final isFilled = starVal <= _selectedRating;
                  return InkWell(
                    onTap: () => setState(() => _selectedRating = starVal),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Icon(
                        Icons.star,
                        size: 20,
                        color: isFilled ? const Color(0xFF8C4700) : const Color(0xFFCCD1CC),
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AppTextField(
            controller: _commentController,
            hint: 'Tuliskan pengalaman atau info fasilitas nugas...',
            maxLines: 3,
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: AppButton(
              text: 'Kirim Ulasan',
              isFullWidth: false,
              height: 40,
              isLoading: _isSubmitting,
              onPressed: _handlePost,
            ),
          ),
          if (widget.reviews.isNotEmpty) ...[
            const SizedBox(height: 16),
            const Divider(color: _ReviewBoxColors.border, height: 1),
            const SizedBox(height: 14),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visibleReviews.length,
              itemBuilder: (context, index) {
                return StudentReviewCard(review: visibleReviews[index]);
              },
            ),
            if (total > 2) ...[
              const SizedBox(height: 8),
              InkWell(
                onTap: () => setState(() => _isExpanded = !_isExpanded),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF2F4F0),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _ReviewBoxColors.border),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isExpanded ? 'Sembunyikan Sebagian Ulasan' : 'Lihat Selengkapnya ($total Ulasan)',
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF155E38),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        _isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        size: 18,
                        color: const Color(0xFF155E38),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
