import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class _OtpColors {
  static const Color surface = Color(0xFFFFFFFF);
  static const Color borderDefault = Color(0xFFD8DCD6);
  static const Color borderFocus = Color(0xFF111412);
  static const Color textDefault = Color(0xFF111412);
  static const Color errorBg = Color(0xFFFCE8E6);
  static const Color errorBorder = Color(0xFFA62115);
  static const Color errorText = Color(0xFFA62115);
}

class OtpDigitInputRow extends StatefulWidget {
  final int length;
  final bool isError;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onCompleted;

  const OtpDigitInputRow({
    super.key,
    this.length = 6,
    this.isError = false,
    this.onChanged,
    this.onCompleted,
  });

  @override
  State<OtpDigitInputRow> createState() => _OtpDigitInputRowState();
}

class _OtpDigitInputRowState extends State<OtpDigitInputRow> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _focusNodes = List.generate(widget.length, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (var c in _controllers) {
      c.dispose();
    }
    for (var f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String _getOtpString() {
    return _controllers.map((e) => e.text).join();
  }

  void _onDigitChanged(int index, String value) {
    if (value.isNotEmpty) {
      if (value.length > 1) {
        _controllers[index].text = value.substring(value.length - 1);
      }
      if (index < widget.length - 1) {
        _focusNodes[index + 1].requestFocus();
      } else {
        _focusNodes[index].unfocus();
      }
    }
    final fullCode = _getOtpString();
    widget.onChanged?.call(fullCode);
    if (fullCode.length == widget.length) {
      widget.onCompleted?.call(fullCode);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(widget.length, (index) {
        final hasFocus = _focusNodes[index].hasFocus;
        final hasValue = _controllers[index].text.isNotEmpty;

        Color bg = _OtpColors.surface;
        Color border = _OtpColors.borderDefault;
        Color text = _OtpColors.textDefault;
        double width = 1.0;

        if (widget.isError) {
          bg = _OtpColors.errorBg;
          border = _OtpColors.errorBorder;
          text = _OtpColors.errorText;
          width = 1.5;
        } else if (hasFocus) {
          border = _OtpColors.borderFocus;
          width = 2.0;
        } else if (hasValue) {
          border = _OtpColors.borderFocus;
          width = 1.0;
        }

        return Container(
          width: 48,
          height: 54,
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: border, width: width),
          ),
          alignment: Alignment.center,
          child: KeyboardListener(
            focusNode: FocusNode(),
            onKeyEvent: (event) {
              if (event is KeyDownEvent &&
                  event.logicalKey == LogicalKeyboardKey.backspace &&
                  _controllers[index].text.isEmpty &&
                  index > 0) {
                _focusNodes[index - 1].requestFocus();
              }
            },
            child: TextField(
              controller: _controllers[index],
              focusNode: _focusNodes[index],
              textAlign: TextAlign.center,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(2),
              ],
              cursorColor: _OtpColors.borderFocus,
              style: TextStyle(
                fontFamily: 'Inter',
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: text,
              ),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              onChanged: (val) => _onDigitChanged(index, val),
            ),
          ),
        );
      }),
    );
  }
}
