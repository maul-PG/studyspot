import 'package:flutter/material.dart';
import '../icons/studyspot_svg_icons.dart';

class BackToTopButton extends StatelessWidget {
  final bool isVisible;
  final ScrollController scrollController;

  const BackToTopButton({
    super.key,
    required this.isVisible,
    required this.scrollController,
  });

  void _scrollToTop() {
    scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isVisible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutBack,
      child: AnimatedOpacity(
        opacity: isVisible ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        child: InkWell(
          onTap: isVisible ? _scrollToTop : null,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: Color(0xFF143D2B),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Color(0x2E000000),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: StudySpotSvgIcons.getIcon(
              AppIconType.arrowUp,
              size: 20,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
