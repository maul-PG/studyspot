import 'package:flutter/material.dart';
import '../icons/studyspot_svg_icons.dart';

class _InputColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color inset = Color(0xFFF8F9F7);
  static const Color borderDefault = Color(0xFFD8DCD6);
  static const Color focusBrand = Color(0xFF143D2B);
  static const Color errorRed = Color(0xFFA62115);
  static const Color textPrimary = Color(0xFF111412);
  static const Color textMuted = Color(0xFF8A918B);
}

class AppTextField extends StatefulWidget {
  final String? label;
  final Widget? labelTrailing;
  final String? hint;
  final TextEditingController? controller;
  final bool isPassword;
  final bool isReadOnly;
  final bool isError;
  final String? errorText;
  final int maxLines;
  final AppIconType? prefixIcon;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final TextInputType? keyboardType;
  final VoidCallback? onTap;

  const AppTextField({
    super.key,
    this.label,
    this.labelTrailing,
    this.hint,
    this.controller,
    this.isPassword = false,
    this.isReadOnly = false,
    this.isError = false,
    this.errorText,
    this.maxLines = 1,
    this.prefixIcon,
    this.suffixIcon,
    this.onChanged,
    this.keyboardType,
    this.onTap,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _obscureText = true;
  bool _isFocused = false;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Color borderColor = _InputColors.borderDefault;
    double borderWidth = 1.0;

    if (widget.isError || widget.errorText != null) {
      borderColor = _InputColors.errorRed;
      borderWidth = 1.5;
    } else if (_isFocused) {
      borderColor = _InputColors.focusBrand;
      borderWidth = 2.0;
    }

    final bgColor = widget.isReadOnly ? _InputColors.inset : _InputColors.surface;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null || widget.labelTrailing != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (widget.label != null)
                Text(
                  widget.label!,
                  style: const TextStyle(
                    fontFamily: 'Plus Jakarta Sans',
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: _InputColors.textPrimary,
                  ),
                ),
              if (widget.labelTrailing != null) widget.labelTrailing!,
            ],
          ),
          const SizedBox(height: 8),
        ],
        Container(
          height: widget.maxLines > 1 ? null : 48,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: borderColor, width: borderWidth),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: 14,
            vertical: widget.maxLines > 1 ? 12 : 0,
          ),
          child: Row(
            crossAxisAlignment: widget.maxLines > 1
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              if (widget.prefixIcon != null) ...[
                StudySpotSvgIcons.getIcon(
                  widget.prefixIcon!,
                  size: 18,
                  color: _isFocused
                      ? _InputColors.focusBrand
                      : _InputColors.textMuted,
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focusNode,
                  readOnly: widget.isReadOnly,
                  obscureText: widget.isPassword ? _obscureText : false,
                  maxLines: widget.isPassword ? 1 : widget.maxLines,
                  keyboardType: widget.keyboardType,
                  onChanged: widget.onChanged,
                  onTap: widget.onTap,
                  cursorColor: _InputColors.focusBrand,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: _InputColors.textPrimary,
                  ),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: widget.hint,
                    hintStyle: const TextStyle(
                      fontFamily: 'Inter',
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: _InputColors.textMuted,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
              if (widget.isPassword)
                InkWell(
                  onTap: () {
                    setState(() {
                      _obscureText = !_obscureText;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: StudySpotSvgIcons.getIcon(
                      _obscureText ? AppIconType.eye : AppIconType.eyeOff,
                      size: 20,
                      color: _InputColors.textMuted,
                    ),
                  ),
                )
              else if (widget.suffixIcon != null)
                widget.suffixIcon!,
            ],
          ),
        ),
        if (widget.isError && widget.errorText != null) ...[
          const SizedBox(height: 6),
          Text(
            widget.errorText!,
            style: const TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: _InputColors.errorRed,
            ),
          ),
        ],
      ],
    );
  }
}
