import '../../gen/l10n/app_localizations.dart';
import 'strings.dart';

/// Checks for input fields:
///
/// ```dart
/// AppTextField(validator: Validate(l10n).email)
/// AppTextField(validator: Validate(l10n).all([
///   Validate(l10n).required,
///   Validate(l10n).minLength(3),
/// ]))
/// ```
///
/// Every check except [required] accepts an empty field, so an optional field
/// needs no extra code. [email], [phone] and [password] are always required.
final class Validate {
  const Validate(this._l10n);

  final AppLocalizations _l10n;

  String? required(String? text) =>
      text == null || text.trim().isEmpty ? _l10n.validateRequired : null;

  String? email(String? text) =>
      required(text) ?? (text!.isEmail ? null : _l10n.validateEmail);

  /// Accepts spaces and symbols between 7 to 15 digits, the international
  /// limit.
  String? phone(String? text) {
    final missing = required(text);
    if (missing != null) return missing;
    final count = text!.digits.length;
    final isPlain = !RegExp(r'[^0-9+()\-./\s]').hasMatch(text);
    return isPlain && count >= 7 && count <= 15 ? null : _l10n.validatePhone;
  }

  /// A new password. Length matters more than symbols, that is also what
  /// security experts (NIST) recommend.
  String? password(String? text) =>
      required(text) ?? (text!.length < 8 ? _l10n.validatePassword(8) : null);

  /// Repeats another field: `validator: (t) => validate.same(t, _password.text)`
  String? same(String? text, String other) =>
      required(text) ?? (text == other ? null : _l10n.validateSame);

  String? webAddress(String? text) => _optional(
    text,
    (text) => text.isWebAddress ? null : _l10n.validateWebAddress,
  );

  String? Function(String?) minLength(int length) =>
      (text) => _optional(
        text,
        (text) =>
            text.trim().length >= length ? null : _l10n.validateLength(length),
      );

  /// A number between [min] and [max]. A comma works as well as a point.
  String? Function(String?) number({num? min, num? max}) =>
      (text) => _optional(text, (text) {
        final number = num.tryParse(text.trim().replaceAll(',', '.'));
        final isFine =
            number != null &&
            (min == null || number >= min) &&
            (max == null || number <= max);
        return isFine ? null : _l10n.validateNumber;
      });

  /// Shows the message of the first check that fails.
  String? Function(String?) all(List<String? Function(String?)> checks) =>
      (text) {
        for (final check in checks) {
          final message = check(text);
          if (message != null) return message;
        }
        return null;
      };

  String? _optional(String? text, String? Function(String text) check) =>
      text == null || text.trim().isEmpty ? null : check(text);
}
