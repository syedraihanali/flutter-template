import 'package:flutter/widgets.dart' show StringCharacters;

import 'id.dart';

extension StringTools on String {
  /// `hello` → `Hello`
  String get capitalized {
    if (isEmpty) return this;
    final letters = characters;
    return letters.first.toUpperCase() + letters.skip(1).string;
  }

  /// `john van dyke` → `John Van Dyke`
  String get titleCase => split(' ').map((word) => word.capitalized).join(' ');

  /// `Ada Lovelace` → `AL`, `ada` → `A`, empty → `?`
  String get initials {
    final words = trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    if (words.isEmpty) return '?';
    final first = words.first.characters.first;
    final last = words.length > 1 ? words.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  /// Cuts a long text: `'A long text'.shortened(6)` → `A long…`. Emojis stay
  /// complete.
  String shortened(int maxLength) {
    final letters = characters;
    return letters.length <= maxLength
        ? this
        : '${letters.take(maxLength).string.trimRight()}…';
  }

  /// Hides all but the last letters: `4242424242424242` → `•••• 4242`
  String masked({int visible = 4}) =>
      length <= visible ? this : '•••• ${substring(length - visible)}';

  /// Null when there is only empty space, so `??` works:
  /// `name.orNull ?? 'Guest'`
  String? get orNull => trim().isEmpty ? null : this;

  bool containsText(String other) =>
      toLowerCase().contains(other.trim().toLowerCase());

  /// `+1 (555) 01-02` → `15550102`
  String get digits => replaceAll(RegExp('[^0-9]'), '');

  /// `Hello, World!` → `hello-world`, for links and file names.
  String get slug => toLowerCase()
      .replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');

  bool get isEmail => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$').hasMatch(trim());

  bool get isWebAddress {
    final uri = Uri.tryParse(trim());
    return uri != null &&
        uri.scheme.startsWith('http') &&
        uri.host.contains('.');
  }

  /// Always the same number for the same text, for example to give every person
  /// one of a few colors.
  int get steadyNumber => Id.number(this);
}
