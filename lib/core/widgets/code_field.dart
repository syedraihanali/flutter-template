import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../animations/motion.dart';
import '../theme/app_text.dart';
import '../ui/context_extensions.dart';
import '../ui/scale.dart';

/// Boxes for a code from an SMS, an email or for a PIN.
///
/// It is one field, so pasting works and the phone can fill in the code from
/// the message.
class CodeField extends StatefulWidget {
  const CodeField({
    required this.onCompleted,
    this.length = 6,
    this.controller,
    this.hasError = false,
    this.isHidden = false,
    this.hasFocusAtStart = true,
    super.key,
  });

  /// Runs when the last digit was typed.
  final ValueChanged<String> onCompleted;
  final int length;
  final TextEditingController? controller;

  /// Shows red boxes.
  final bool hasError;

  /// Shows dots instead of digits, for a PIN.
  final bool isHidden;
  final bool hasFocusAtStart;

  @override
  State<CodeField> createState() => _CodeFieldState();
}

class _CodeFieldState extends State<CodeField> {
  final FocusNode _focus = FocusNode();
  late final TextEditingController _controller =
      widget.controller ?? TextEditingController();

  @override
  void dispose() {
    _focus.dispose();
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _change(String text) {
    if (text.length == widget.length) widget.onCompleted(text);
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      ExcludeSemantics(
        child: AnimatedBuilder(
          animation: Listenable.merge([_controller, _focus]),
          builder: (context, _) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            // Digits are always written from left to right.
            textDirection: TextDirection.ltr,
            children: [
              for (var i = 0; i < widget.length; i++)
                Flexible(child: _buildBox(context, i)),
            ],
          ),
        ),
      ),
      // The real field lies invisible over the boxes.
      Positioned.fill(
        child: Opacity(
          opacity: 0,
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            autofocus: widget.hasFocusAtStart,
            showCursor: false,
            enableInteractiveSelection: false,
            keyboardType: TextInputType.number,
            autofillHints: const [AutofillHints.oneTimeCode],
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(widget.length),
            ],
            decoration: InputDecoration(
              labelText: context.l10n.code,
              border: InputBorder.none,
            ),
            onChanged: _change,
          ),
        ),
      ),
    ],
  );

  Widget _buildBox(BuildContext context, int index) {
    final colors = context.colors;
    final text = _controller.text;
    final isNext = _focus.hasFocus && index == text.length;
    final color = widget.hasError
        ? colors.danger
        : isNext
        ? colors.primary
        : colors.border;
    return AnimatedContainer(
      duration: Motion.fast,
      width: 46.w,
      height: 54.h,
      margin: EdgeInsets.symmetric(horizontal: 4.w),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: context.corners.input,
        border: Border.all(color: color, width: isNext ? 1.8 : 1),
      ),
      child: Text(
        index >= text.length
            ? ''
            : widget.isHidden
            ? '•'
            : text[index],
        style: AppText.s20.w600.steadyDigits,
      ),
    );
  }
}
