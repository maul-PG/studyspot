import 'package:flutter/material.dart';

class _FilterChipColors {
  static const Color activeBg = Color(0xFF111412);
  static const Color activeText = Color(0xFFFFFFFF);
  static const Color inactiveBg = Color(0xFFFFFFFF);
  static const Color inactiveBorder = Color(0xFFD8DCD6);
  static const Color inactiveText = Color(0xFF111412);
}

class FilterChipItem extends StatefulWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const FilterChipItem({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<FilterChipItem> createState() => _FilterChipItemState();
}

class _FilterChipItemState extends State<FilterChipItem> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bg = widget.isSelected
        ? _FilterChipColors.activeBg
        : _FilterChipColors.inactiveBg;
    final text = widget.isSelected
        ? _FilterChipColors.activeText
        : _FilterChipColors.inactiveText;
    final border = widget.isSelected
        ? null
        : Border.all(color: _FilterChipColors.inactiveBorder, width: 1.0);

    return AnimatedScale(
      scale: _isPressed ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        onTap: widget.onTap,
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: border,
          ),
          child: Text(
            widget.label,
            style: TextStyle(
              fontFamily: 'Plus Jakarta Sans',
              fontSize: 13.5,
              fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w500,
              color: text,
            ),
          ),
        ),
      ),
    );
  }
}
