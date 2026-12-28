import '../../../core/core.dart';
import '../data/cart_repository.dart';
import '../model/product.dart';

extension CartItemPrice on CartItem {
  Money get total => Money(price, currency) * quantity;
}

extension CartPrice on List<CartItem> {
  /// The list must not be empty, because then there is no currency.
  Money get total => map((item) => item.total).reduce((a, b) => a + b);
}

final cartProvider = StreamProvider<List<CartItem>>(
  (ref) => ref.watch(cartRepositoryProvider).watchAll(),
);

/// The number on the tab and on the cart button.
final Provider<int> cartCountProvider = Provider(
  (ref) => ref.watch(cartProvider).value?.map((item) => item.quantity).sum ?? 0,
);

/// Null for an empty cart.
final cartTotalProvider = Provider<Money?>((ref) {
  final items = ref.watch(cartProvider).value ?? const [];
  return items.isEmpty ? null : items.total;
});

final cartActionsProvider = Provider<CartActions>(CartActions.new);

/// Changes the cart and sends it as an order.
final class CartActions {
  const CartActions(this._ref);

  /// Belongs to the cart as it is now. As long as nothing changes, every try to
  /// order uses the same key, and the server creates only one order. It is
  /// saved, because the app may be closed before the answer arrives.
  static const Pref<String> _orderKey = Pref('shop_order_key', '');

  final Ref _ref;

  CartRepository get _cart => _ref.read(cartRepositoryProvider);
  KeyValueStore get _store => _ref.read(keyValueStoreProvider);

  Future<void> _change(Future<void> Function() change) async {
    await _store.remove(_orderKey);
    await change();
  }

  Future<void> add(Product product, {int quantity = 1}) async {
    await _change(() => _cart.add(product, quantity: quantity));
    _ref.read(eventsProvider).emit('cart_added', {'product': product.id});
  }

  Future<void> setQuantity(CartItem item, int quantity) =>
      _change(() => _cart.setQuantity(item.productId, quantity));

  Future<void> putBack(CartItem item) => _change(() => _cart.putBack(item));

  /// Returns the id of the order.
  Future<String> order() async {
    final items = await _cart.all();
    final total = items.total;
    var key = _store.read(_orderKey);
    if (key.isEmpty) await _store.write(_orderKey, key = Id.create());

    final json = await _ref
        .read(apiClientProvider)
        .post(
          '/orders',
          data: {
            'lines': [
              for (final item in items)
                {'product_id': item.productId, 'quantity': item.quantity},
            ],
            // Only so the server can tell when the user saw an old price.
            'total': total.minor,
            'currency': total.currency,
          },
          idempotencyKey: key,
        );
    await _change(_cart.clear);
    _ref.read(eventsProvider).emit('order_placed');
    return (json.getMapOrNull('data') ?? json).requireString('id');
  }
}
