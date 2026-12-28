import '../../../core/data.dart';
import '../model/product.dart';
import 'cart_repository.drift.dart';
import 'cart_table.dart';
import 'cart_table.drift.dart';

export 'cart_table.drift.dart' show CartItem;

@DriftAccessor(tables: [CartItems])
class CartRepository extends DatabaseAccessor<GeneratedDatabase>
    with $CartRepositoryMixin {
  CartRepository(super.attachedDatabase);

  Stream<List<CartItem>> watchAll() => (select(
    cartItems,
  )..orderBy([(item) => OrderingTerm.asc(item.addedAt)])).watch();

  Future<List<CartItem>> all() => select(cartItems).get();

  /// Adds [quantity] to what is already in the cart.
  Future<void> add(Product product, {int quantity = 1}) =>
      into(cartItems).insert(
        CartItemsCompanion.insert(
          productId: product.id,
          name: product.name,
          image: Value(product.image),
          price: product.price.minor,
          currency: product.price.currency,
          quantity: quantity,
        ),
        onConflict: DoUpdate(
          (old) => CartItemsCompanion.custom(
            quantity: old.quantity + Variable(quantity),
            price: Variable(product.price.minor),
            currency: Variable(product.price.currency),
            name: Variable(product.name),
          ),
        ),
      );

  /// Nothing is left with 0.
  Future<void> setQuantity(String productId, int quantity) => quantity <= 0
      ? (delete(
          cartItems,
        )..where((item) => item.productId.equals(productId))).go()
      : (update(cartItems)..where((item) => item.productId.equals(productId)))
            .write(CartItemsCompanion(quantity: Value(quantity)));

  /// Puts a removed item back.
  Future<void> putBack(CartItem item) =>
      into(cartItems).insertOnConflictUpdate(item.toCompanion(false));

  Future<void> clear() => delete(cartItems).go();
}

final cartRepositoryProvider = Provider<CartRepository>(
  (ref) => CartRepository(ref.watch(databaseProvider)),
);
