/// Replaces secret values, so [value] can be written to a log.
///
/// Works on decoded JSON: maps, lists and plain values. A key counts as secret
/// when its name contains one of the words below.
Object? redact(Object? value) => switch (value) {
  Map() => {
    for (final MapEntry(:key, value: item) in value.entries)
      key: _isSecret('$key') ? '(hidden)' : redact(item),
  },
  List() => [for (final item in value) redact(item)],
  _ => value,
};

const _secretWords = [
  'authorization',
  'cardnumber',
  'cookie',
  'credential',
  'cvc',
  'cvv',
  'iban',
  'otp',
  'passcode',
  'password',
  'secret',
  'token',
];

bool _isSecret(String key) {
  final name = key.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
  return name == 'pin' || _secretWords.any(name.contains);
}
