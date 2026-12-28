import '../../../app/routes.dart';
import '../../../core/ui.dart';
import '../controller/cart_controller.dart';
import '../controller/products_controller.dart';
import '../model/product.dart';
import 'shop_screen.dart';
import 'widget/price_text.dart';

class ProductScreen extends ConsumerWidget {
  const ProductScreen({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(actions: const [CartButton()]),
    body: AsyncView(
      value: ref.watch(productProvider(id)),
      onRetry: () => ref.invalidate(productProvider(id)),
      builder: _Product.new,
    ),
  );
}

class _Product extends ConsumerStatefulWidget {
  const _Product(this.product);

  final Product product;

  @override
  ConsumerState<_Product> createState() => _ProductState();
}

class _ProductState extends ConsumerState<_Product> {
  int _quantity = 1;

  Future<void> _add() async {
    final l10n = context.l10n;
    final messenger = ref.read(messengerProvider);
    final router = GoRouter.of(context);
    final isAdded = await messenger.attempt(
      () => ref
          .read(cartActionsProvider)
          .add(widget.product, quantity: _quantity),
    );
    if (!isAdded) return;
    messenger.action(
      l10n.shopAdded,
      label: l10n.shopCart,
      onTap: () => router.push(Routes.cart),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final product = widget.product;
    return PageWidth(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: EdgeInsets.all(16.w),
              children: [
                AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Hero(
                    tag: 'product-${product.id}',
                    child: AppImage(
                      product.image,
                      width: double.infinity,
                      borderRadius: context.corners.card,
                      semanticLabel: product.name,
                    ),
                  ),
                ),
                const Gap(16),
                Text(product.name, style: AppText.headline),
                const Gap(8),
                PriceText(product, style: AppText.title),
                const Gap(16),
                Text(product.text, style: AppText.body),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.all(16.w),
              child: Row(
                children: [
                  if (!product.isSoldOut) ...[
                    QuantityStepper(
                      value: _quantity,
                      max: product.stock ?? 99,
                      onChanged: (value) => setState(() => _quantity = value),
                    ),
                    const Gap(12),
                  ],
                  Expanded(
                    child: AppButton(
                      label: product.isSoldOut
                          ? l10n.shopSoldOut
                          : l10n.shopAdd,
                      onPressed: product.isSoldOut ? null : _add,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
