import 'package:flutter/material.dart';
import '../icons/studyspot_svg_icons.dart';

enum AppButtonVariant { primary, outlined, dangerSolid, dangerOutlined }

class _ButtonColors {
  static const Color primaryBg = Color(0xFF111412);
  static const Color primaryText = Color(0xFFFFFFFF);
  static const Color outlinedBg = Color(0xFFFFFFFF);
  static const Color outlinedBorder = Color(0xFFD8DCD6);
  static const Color outlinedText = Color(0xFF111412);
  static const Color dangerSolidBg = Color(0xFFA62115);
  static const Color dangerSolidText = Color(0xFFFFFFFF);
  static const Color dangerOutlinedBg = Color(0xFFFFFFFF);
  static const Color dangerOutlinedBorder = Color(0xFFA62115);
  static const Color dangerOutlinedText = Color(0xFFA62115);
  static const Color disabledBg = Color(0xFFE4E7E2);
  static const Color disabledText = Color(0xFF8A918B);
  static const Color disabledBorder = Color(0xFFD8DCD6);
}

class AppButton extends StatefulWidget {
  final String text;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final double height;
  final AppIconType? icon;
  final Widget? iconWidget;
  final bool isLoading;
  final bool isFullWidth;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.height = 48,
    this.icon,
    this.iconWidget,
    this.isLoading = false,
    this.isFullWidth = true,
  });

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final bool isEnabled = widget.onPressed != null && !widget.isLoading;

    Color bg;
    Color textColor;
    Border? border;

    if (!isEnabled) {
      bg = _ButtonColors.disabledBg;
      textColor = _ButtonColors.disabledText;
      border = Border.all(color: _ButtonColors.disabledBorder, width: 1.0);
    } else {
      switch (widget.variant) {
        case AppButtonVariant.outlined:
          bg = _ButtonColors.outlinedBg;
          textColor = _ButtonColors.outlinedText;
          border = Border.all(color: _ButtonColors.outlinedBorder, width: 1.0);
          break;
        case AppButtonVariant.dangerSolid:
          bg = _ButtonColors.dangerSolidBg;
          textColor = _ButtonColors.dangerSolidText;
          break;
        case AppButtonVariant.dangerOutlined:
          bg = _ButtonColors.dangerOutlinedBg;
          textColor = _ButtonColors.dangerOutlinedText;
          border = Border.all(color: _ButtonColors.dangerOutlinedBorder, width: 1.0);
          break;
        case AppButtonVariant.primary:
          bg = _ButtonColors.primaryBg;
          textColor = _ButtonColors.primaryText;
          break;
      }
    }

    final buttonContent = Row(
      mainAxisSize: widget.isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (widget.isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(textColor),
            ),
          ),
          const SizedBox(width: 8),
        ] else if (widget.iconWidget != null) ...[
          widget.iconWidget!,
          const SizedBox(width: 8),
        ] else if (widget.icon != null) ...[
          StudySpotSvgIcons.getIcon(
            widget.icon!,
            size: 18,
            color: textColor,
          ),
          const SizedBox(width: 8),
        ],
        Text(
          widget.text,
          style: TextStyle(
            fontFamily: 'Plus Jakarta Sans',
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: textColor,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );

    return AnimatedScale(
      scale: _isPressed && isEnabled ? 0.97 : 1.0,
      duration: const Duration(milliseconds: 140),
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        onTapDown: isEnabled ? (_) => setState(() => _isPressed = true) : null,
        onTapUp: isEnabled ? (_) => setState(() => _isPressed = false) : null,
        onTapCancel: isEnabled ? () => setState(() => _isPressed = false) : null,
        onTap: isEnabled ? widget.onPressed : null,
        child: Container(
          height: widget.height,
          width: widget.isFullWidth ? double.infinity : null,
          padding: EdgeInsets.symmetric(horizontal: widget.isFullWidth ? 16 : 20),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: border,
          ),
          alignment: Alignment.center,
          child: buttonContent,
        ),
      ),
    );
  }
}
