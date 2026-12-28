import 'package:flutter_test/flutter_test.dart';
import 'package:template_flutter/app/routes.dart';
import 'package:template_flutter/core/ui.dart';
import 'package:template_flutter/features/shop/controller/cart_controller.dart';
import 'package:template_flutter/features/shop/controller/products_controller.dart';
import 'package:template_flutter/features/shop/data/cart_repository.dart';
import 'package:template_flutter/features/shop/model/product.dart';

import '../helpers/fake_server.dart';
import '../helpers/pump.dart';
import '../helpers/started_app.dart';

const Json _tea = {
  'id': 'tea',
  'name': 'Green tea',
  'price': 450,
  'currency': 'EUR',
  'stock': 5,
};

void main() {
  final tea = Product.fromJson(_tea);
  late int orderStatus;
  setUp(() => orderStatus = 200);

  Answer answer(dynamic request) => switch (request.path) {
    '/products' => (
      200,
      {
        'data': [_tea],
        'has_more': false,
      },
    ),
    '/products/tea' => (200, _tea),
    '/orders' => (orderStatus, {'id': 'order-1'}),
    _ => (404, <String, Object>{}),
  };

  test('the cart adds up', () async {
    final app = startedApp(server: FakeServer(answer));
    final cart = app.read(cartActionsProvider);
    await cart.add(tea, quantity: 2);
    await cart.add(tea);
    final items = await app.read(cartRepositoryProvider).all();
    expect(items.single.quantity, 3);
    expect(items.single.total, const Money(1350, 'EUR'));
    await cart.setQuantity(items.single, 0);
    expect(await app.read(cartRepositoryProvider).all(), isEmpty);
  });

  test('an order keeps its key until it worked', () async {
    final app = startedApp(server: FakeServer(answer));
    final cart = app.read(cartActionsProvider);
    await cart.add(tea);

    orderStatus = 422;
    await expectLater(cart.order(), throwsA(isA<Failure>()));
    orderStatus = 200;
    expect(await cart.order(), 'order-1');
    expect(await app.read(cartRepositoryProvider).all(), isEmpty);

    await cart.add(tea);
    await cart.order();
    final keys = [
      for (final request in app.server.requests)
        request.headers['Idempotency-Key'],
    ];
    expect(keys[0], isNotNull);
    expect(keys[1], keys[0]);
    expect(keys[2], isNot(keys[0]));
  });

  testWidgets('from the list into the cart', (tester) async {
    tester.useScreen(phone);
    final app = startedApp(server: FakeServer(answer));
    await app.open(tester, path: Routes.shop);
    await tester.runAsync(() => app.container.read(productsProvider.future));
    await tester.wait();
    await tester.tap(find.text('Green tea'));
    await tester.wait();
    await tester.runAsync(
      () => app.container.read(productProvider('tea').future),
    );
    await tester.wait();
    await tester.tap(find.text('Add to cart'));
    await tester.wait();
    await tester.tap(find.text('Cart')); // on the message
    await tester.wait();
    expect(find.text('Order now'), findsOneWidget);
    await tester.closeApp();
  });
}
