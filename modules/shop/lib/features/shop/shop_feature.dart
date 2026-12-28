import '../../app/routes.dart';
import '../../core/ui.dart';
import 'controller/cart_controller.dart';
import 'presentation/cart_screen.dart';
import 'presentation/product_screen.dart';
import 'presentation/shop_screen.dart';

final class ShopFeature extends AppFeature {
  const ShopFeature();

  @override
  String get name => 'shop';

  @override
  List<AppTab> get tabs => [
    AppTab(
      path: Routes.shop,
      label: (l10n) => l10n.shopTab,
      icon: Icons.storefront_outlined,
      selectedIcon: Icons.storefront_rounded,
      badge: cartCountProvider,
      builder: (_, _) => const ShopScreen(),
    ),
  ];

  @override
  List<RouteBase> get routes => [
    appRoute(
      Routes.product(':id'),
      (state) => ProductScreen(id: state.pathParameters['id']!),
    ),
    appRoute(Routes.cart, (_) => const CartScreen()),
  ];
}
