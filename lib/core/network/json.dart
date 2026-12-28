import '../errors/failure.dart';

/// A decoded JSON object.
typedef Json = Map<String, dynamic>;

/// Reads values without crashing when the server sends something unusual: a
/// number as text, a missing key or null.
///
/// ```dart
/// factory Order.fromJson(Json json) => Order(
///   id: json.requireString('id'),
///   total: json.getDouble('total'),
///   city: json.getString('address.city'),
///   createdAt: json.getDate('created_at'),
///   items: json.getList('items', OrderItem.fromJson),
/// );
/// ```
///
/// A key may be a path with dots, as in `address.city`. The methods with
/// `OrNull` tell you that a value is missing, the others return a default.
extension JsonReader on Json {
  /// The raw value at [path], or null.
  Object? at(String path) {
    if (containsKey(path)) return this[path];
    Object? value = this;
    for (final name in path.split('.')) {
      if (value is! Map) return null;
      value = value[name];
    }
    return value;
  }

  bool has(String path) => at(path) != null;

  // Text

  String? getStringOrNull(String path) => switch (at(path)) {
    final String text => text,
    final num number => '$number',
    final bool flag => '$flag',
    _ => null,
  };

  String getString(String path, {String or = ''}) =>
      getStringOrNull(path) ?? or;

  /// For a value the object makes no sense without, such as its id.
  String requireString(String path) {
    final text = getStringOrNull(path);
    if (text != null && text.isNotEmpty) return text;
    throw Failure(FailureType.badData, cause: '"$path" is missing in $keys');
  }

  // Numbers

  int? getIntOrNull(String path) => switch (at(path)) {
    final int number => number,
    final double number when number.isFinite => number.round(),
    final String text =>
      int.tryParse(text.trim()) ?? double.tryParse(text.trim())?.round(),
    _ => null,
  };

  int getInt(String path, {int or = 0}) => getIntOrNull(path) ?? or;

  double? getDoubleOrNull(String path) => switch (at(path)) {
    final num number => number.toDouble(),
    final String text => double.tryParse(text.trim()),
    _ => null,
  };

  double getDouble(String path, {double or = 0}) => getDoubleOrNull(path) ?? or;

  // Yes and no

  bool? getBoolOrNull(String path) => switch (at(path)) {
    final bool flag => flag,
    1 || '1' || 'true' || 'yes' || 'True' => true,
    0 || '0' || 'false' || 'no' || 'False' => false,
    _ => null,
  };

  bool getBool(String path, {bool or = false}) => getBoolOrNull(path) ?? or;

  // Dates

  /// Understands ISO 8601 text and Unix time in seconds or milliseconds.
  ///
  /// The result is UTC, call `toLocal()` before showing it. A time without a
  /// zone counts as UTC, because that is what servers mean. A plain date such as
  /// `2026-05-01` has no zone and stays that day everywhere.
  DateTime? getDateOrNull(String path) {
    final text = getStringOrNull(path)?.trim().toUpperCase() ?? '';
    // Unix time has at least 9 digits, "20260501" is a day.
    if (RegExp(r'^-?\d{9,}$').hasMatch(text)) {
      final number = int.parse(text);
      // 100 billion seconds is the year 5138, so bigger ones are milliseconds.
      final isSeconds = number.abs() < 100000000000;
      return DateTime.fromMillisecondsSinceEpoch(
        isSeconds ? number * 1000 : number,
        isUtc: true,
      );
    }
    final date = DateTime.tryParse(text);
    if (date == null || !text.contains(':')) return date;
    return _zone.hasMatch(text) ? date.toUtc() : DateTime.parse('${text}Z');
  }

  /// A missing date becomes [or], or 1 January 1970.
  DateTime getDate(String path, {DateTime? or}) =>
      getDateOrNull(path) ??
      or ??
      DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);

  // Objects and lists

  Json? getMapOrNull(String path) => switch (at(path)) {
    final Map<dynamic, dynamic> map => Json.from(map),
    _ => null,
  };

  Json getMap(String path) => getMapOrNull(path) ?? {};

  T? getObjectOrNull<T>(String path, T Function(Json json) parse) {
    final map = getMapOrNull(path);
    return map == null ? null : parse(map);
  }

  /// Every object of a list. Entries that are not objects are left out.
  List<T> getList<T>(String path, T Function(Json json) parse) => [
    if (at(path) case final List<dynamic> items)
      for (final item in items)
        if (item is Map) parse(Json.from(item)),
  ];

  /// A list of plain texts, such as tags or image addresses.
  List<String> getStrings(String path) => [
    if (at(path) case final List<dynamic> items)
      for (final item in items)
        if (item is String || item is num) '$item',
  ];

  /// The value of an enum by its name. `in_progress`, `in-progress` and
  /// `IN_PROGRESS` all find `inProgress`.
  T getEnum<T extends Enum>(String path, List<T> values, {required T or}) {
    final name = _plain(getString(path));
    for (final value in values) {
      if (_plain(value.name) == name) return value;
    }
    return or;
  }

  static final RegExp _zone = RegExp(r'(Z|[+-]\d{2}(:?\d{2})?)$');

  static String _plain(String name) =>
      name.toLowerCase().replaceAll(RegExp('[^a-z0-9]'), '');
}
