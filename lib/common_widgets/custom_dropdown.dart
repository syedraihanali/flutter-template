import 'package:material_ui/material_ui.dart';
import '../constants/text_font_style.dart';

/// Dropdown that looks like `CustomTextFormField` and works inside a Form.
class CustomDropdown<T> extends StatelessWidget {
  const CustomDropdown({
    super.key,
    required this.items,
    required this.onChanged,
    required this.itemLabel,
    this.value,
    this.hintText,
    this.labelText,
    this.validator,
  });

  final List<T> items;
  final ValueChanged<T?>? onChanged;

  /// Text of one item: `(country) => country.name`.
  final String Function(T item) itemLabel;
  final T? value;
  final String? hintText;
  final String? labelText;
  final String? Function(T?)? validator;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      validator: validator,
      onChanged: onChanged,
      style: TextFontStyle.textStyle14c202020DMSans400,
      decoration: InputDecoration(hintText: hintText, labelText: labelText),
      items: [
        for (final T item in items)
          DropdownMenuItem<T>(
            value: item,
            child: Text(itemLabel(item), overflow: TextOverflow.ellipsis),
          ),
      ],
    );
  }
}
