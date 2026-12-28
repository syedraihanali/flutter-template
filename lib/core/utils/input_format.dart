import 'package:flutter/services.dart';

/// Changes what the user types while typing:
/// `AppTextField(formatters: [InputFormat.cardNumber])`.
abstract final class InputFormat {
  static final TextInputFormatter digits =
      FilteringTextInputFormatter.digitsOnly;

  /// A number with up to [places] decimals. A comma is accepted, too.
  static TextInputFormatter decimal({int places = 2}) =>
      TextInputFormatter.withFunction(
        (before, after) =>
            RegExp('^\\d*([.,]\\d{0,$places})?\$').hasMatch(after.text)
            ? after
            : before,
      );

  /// `4242 4242 4242 4242`
  static final TextInputFormatter cardNumber = _groups([4, 4, 4, 4, 3], ' ');

  /// `12/28`
  static final TextInputFormatter expiryDate = _groups([2, 2], '/');

  static final TextInputFormatter upperCase = TextInputFormatter.withFunction(
    (_, after) => after.copyWith(text: after.text.toUpperCase()),
  );

  /// Letters, digits, dot and underscore in lower case, for user names.
  static final TextInputFormatter userName = TextInputFormatter.withFunction(
    (before, after) => RegExp(r'^[a-zA-Z0-9._]*$').hasMatch(after.text)
        ? after.copyWith(text: after.text.toLowerCase())
        : before,
  );

  static TextInputFormatter maxLength(int length) =>
      LengthLimitingTextInputFormatter(length);

  /// Splits digits into groups. Groups that are not full stay as they are.
  static TextInputFormatter _groups(List<int> sizes, String separator) =>
      TextInputFormatter.withFunction((before, after) {
        final max = sizes.reduce((a, b) => a + b);
        String digitsOf(String text) => text.replaceAll(RegExp('[^0-9]'), '');
        var digits = digitsOf(after.text);
        if (digits.length > max) digits = digits.substring(0, max);

        final text = StringBuffer();
        var group = 0;
        var inGroup = 0;
        for (var i = 0; i < digits.length; i++) {
          if (inGroup == sizes[group]) {
            text.write(separator);
            group++;
            inGroup = 0;
          }
          text.write(digits[i]);
          inGroup++;
        }

        // The cursor stays behind the same digit as before.
        final cursor = after.selection.baseOffset;
        final digitsBefore = cursor < 0
            ? digits.length
            : digitsOf(after.text.substring(0, cursor)).length;
        final result = text.toString();
        var position = 0;
        for (var seen = 0; seen < digitsBefore && position < result.length;) {
          if (result[position] != separator) seen++;
          position++;
        }
        return TextEditingValue(
          text: result,
          selection: TextSelection.collapsed(offset: position),
        );
      });
}
