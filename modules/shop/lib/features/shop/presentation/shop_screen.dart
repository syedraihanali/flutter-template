import '../../../app/routes.dart';
import '../../../core/ui.dart';
import '../controller/cart_controller.dart';
import '../controller/products_controller.dart';
import '../model/product.dart';
import 'widget/price_text.dart';

class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(productsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.shopTab), actions: const [CartButton()]),
      body: PageWidth(
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16.w, 4.h, 16.w, 8.h),
              child: AppSearchField(
                hint: l10n.shopSearch,
                onSearch: ref.read(productSearchProvider.notifier).search,
              ),
            ),
            Expanded(
              child: PagedListView(
                value: ref.watch(productsProvider),
                onRefresh: controller.refresh,
                onLoadMore: controller.loadMore,
                empty: EmptyView(
                  icon: Icons.search_off_rounded,
                  title: l10n.shopEmpty,
                ),
                itemBuilder: (context, product) =>
                    _ProductTile(product, key: ValueKey(product.id)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile(this.product, {super.key});

  final Product product;

  @override
  Widget build(BuildContext context) => AppCard(
    padding: EdgeInsets.all(12.r),
    onTap: () => context.push(Routes.product(product.id)),
    child: Row(
      children: [
        Hero(
          tag: 'product-${product.id}',
          child: AppImage(
            product.image,
            width: 72.r,
            height: 72.r,
            borderRadius: context.corners.small,
          ),
        ),
        const Gap(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                product.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.label,
              ),
              const Gap(6),
              PriceText(product),
            ],
          ),
        ),
        if (product.isSoldOut)
          AppBadge(context.l10n.shopSoldOut, color: context.colors.textMuted),
      ],
    ),
  );
}

/// Opens the cart and shows how much is in it.
class CartButton extends ConsumerWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final count = ref.watch(cartCountProvider);
    return IconButton(
      tooltip: context.l10n.shopCart,
      onPressed: () => context.push(Routes.cart),
      icon: Badge.count(
        count: count,
        isLabelVisible: count > 0,
        child: const Icon(Icons.shopping_cart_outlined),
      ),
    );
  }
}
