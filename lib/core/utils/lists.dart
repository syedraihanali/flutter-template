import 'dart:math';

export 'package:collection/collection.dart'
    show
        IterableDoubleExtension,
        IterableExtension,
        IterableIntegerExtension,
        IterableIterableExtension,
        IterableNullableExtension,
        ListEquality,
        ListExtensions,
        MapEquality,
        SetEquality;

// `package:collection` already has firstWhereOrNull, sortedBy, groupListsBy,
// sum, average, whereNotNull and more. These are the few that are missing.
extension IterableTools<T> on Iterable<T> {
  /// Only the first item for every [key]: `people.distinctBy((p) => p.email)`
  List<T> distinctBy(Object? Function(T item) key) {
    final seen = <Object?>{};
    return [
      for (final item in this)
        if (seen.add(key(item))) item,
    ];
  }

  /// Adds up one value of every item: `cart.sumBy((item) => item.price)`
  num sumBy(num Function(T item) value) =>
      fold(0, (sum, item) => sum + value(item));

  /// Puts [separator] between the items, not at the ends.
  List<T> separatedBy(T separator) => [
    for (final (index, item) in indexed) ...[if (index > 0) separator, item],
  ];

  /// Some items by chance.
  List<T> sample(int count, {Random? random}) =>
      (toList()..shuffle(random)).take(count).toList();
}

extension ListTools<T> on List<T> {
  /// A copy where the first item that matches is replaced. For immutable
  /// states: `state.replaceWhere((o) => o.id == order.id, order)`
  List<T> replaceWhere(bool Function(T item) test, T replacement) {
    final index = indexWhere(test);
    return index < 0 ? this : ([...this]..[index] = replacement);
  }

  /// A copy where the item at [from] is at [to] instead, for lists the user can
  /// sort.
  List<T> moved(int from, int to) {
    final copy = [...this];
    final item = copy.removeAt(from);
    return copy..insert(to, item);
  }
}
