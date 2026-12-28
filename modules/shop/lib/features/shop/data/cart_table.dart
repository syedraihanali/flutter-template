import '../../../core/data.dart';

/// What the user wants to buy. It keeps the name and the price from the time it
/// was added, so the cart can be read without internet.
class CartItems extends Table {
  TextColumn get productId => text()();
  TextColumn get name => text()();
  TextColumn get image => text().nullable()();

  /// In the smallest unit of the currency, such as cents.
  IntColumn get price => integer()();
  TextColumn get currency => text()();
  IntColumn get quantity => integer()();
  DateTimeColumn get addedAt => dateTime().clientDefault(utcNow)();

  @override
  Set<Column<Object>> get primaryKey => {productId};
}
