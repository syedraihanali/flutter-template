import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_text.dart';
import '../ui/context_extensions.dart';
import '../ui/gap.dart';

/// An input field with its label above it.
///
/// Validators are in `Validate`, formatters in `InputFormat`. An [error] from
/// the server is shown until the user types again.
class AppTextField extends StatefulWidget {
  const AppTextField({
    this.label,
    this.hint,
    this.controller,
    this.initialValue,
    this.validator,
    this.error,
    this.isPassword = false,
    this.icon,
    this.suffix,
    this.keyboardType,
    this.textInputAction,
    this.capitalization = TextCapitalization.none,
    this.autofillHints,
    this.formatters,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.isReadOnly = false,
    this.isEnabled = true,
    this.hasFocusAtStart = false,
    this.focusNode,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    super.key,
  });

  final String? label;
  final String? hint;
  final TextEditingController? controller;
  final String? initialValue;
  final String? Function(String? text)? validator;

  /// A message from the server: `error: _failure?.fields['email']`.
  final String? error;

  /// Hides the text and adds a button that shows it.
  final bool isPassword;
  final IconData? icon;
  final Widget? suffix;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization capitalization;

  /// Lets the password manager help: `[AutofillHints.email]`. Put the fields
  /// into an `AutofillGroup`.
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? formatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  /// With [isReadOnly] it becomes a field that opens a picker.
  final VoidCallback? onTap;
  final bool isReadOnly;
  final bool isEnabled;
  final bool hasFocusAtStart;
  final FocusNode? focusNode;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  bool _isHidden = true;
  bool _wasChanged = false;

  @override
  void didUpdateWidget(AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.error != oldWidget.error) _wasChanged = false;
  }

  void _change(String text) {
    if (widget.error != null && !_wasChanged) {
      setState(() => _wasChanged = true);
    }
    widget.onChanged?.call(text);
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.label;
    final field = TextFormField(
      controller: widget.controller,
      initialValue: widget.initialValue,
      focusNode: widget.focusNode,
      validator: widget.validator,
      forceErrorText: _wasChanged ? null : widget.error,
      obscureText: widget.isPassword && _isHidden,
      enableSuggestions: !widget.isPassword,
      autocorrect: !widget.isPassword,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.capitalization,
      autofillHints: widget.isEnabled ? widget.autofillHints : null,
      inputFormatters: widget.formatters,
      onChanged: _change,
      onFieldSubmitted: widget.onSubmitted,
      onTap: widget.onTap,
      onTapOutside: (_) => hideKeyboard(),
      readOnly: widget.isReadOnly,
      enabled: widget.isEnabled,
      autofocus: widget.hasFocusAtStart,
      maxLines: widget.isPassword ? 1 : widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: widget.icon == null ? null : Icon(widget.icon),
        suffixIcon: widget.isPassword ? _buildEye(context) : widget.suffix,
      ),
    );
    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Text(label, style: AppText.label)),
        const Gap(6),
        // The screen reader says the label together with the field.
        Semantics(label: label, child: field),
      ],
    );
  }

  Widget _buildEye(BuildContext context) => IconButton(
    tooltip: _isHidden ? context.l10n.showPassword : context.l10n.hidePassword,
    icon: Icon(
      _isHidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
    ),
    onPressed: () => setState(() => _isHidden = !_isHidden),
  );
}

/// Lets the user pick one of a few values. It looks like [AppTextField] and
/// works in a `Form`.
class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    required this.items,
    required this.text,
    required this.onChanged,
    this.value,
    this.label,
    this.hint,
    this.validator,
    super.key,
  });

  final List<T> items;

  /// What the user reads for an item: `(country) => country.name`.
  final String Function(T item) text;

  /// Null switches the field off.
  final ValueChanged<T?>? onChanged;
  final T? value;
  final String? label;
  final String? hint;
  final String? Function(T? value)? validator;

  @override
  Widget build(BuildContext context) {
    final field = DropdownButtonFormField<T>(
      // A new value from outside must be shown.
      key: ValueKey(value),
      initialValue: value,
      isExpanded: true,
      validator: validator,
      onChanged: onChanged,
      borderRadius: context.corners.input,
      dropdownColor: context.colors.surface,
      // Replaces the style around it, so the font has to be in it.
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(hintText: hint),
      items: [
        for (final item in items)
          DropdownMenuItem(
            value: item,
            child: Text(text(item), overflow: TextOverflow.ellipsis),
          ),
      ],
    );
    final label = this.label;
    if (label == null) return field;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(child: Text(label, style: AppText.label)),
        const Gap(6),
        Semantics(label: label, child: field),
      ],
    );
  }
}
