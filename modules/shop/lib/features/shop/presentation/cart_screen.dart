import '../../../core/ui.dart';
import '../controller/cart_controller.dart';
import '../data/cart_repository.dart';

class CartScreen extends ConsumerWidget {
  const CartScreen({super.key});

  Future<void> _order(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final messenger = ref.read(messengerProvider);
    try {
      await ref.read(cartActionsProvider).order();
    } on Failure catch (failure) {
      return failure.type == FailureType.conflict
          ? messenger.warning(l10n.shopPriceChanged)
          : messenger.error(failure);
    }
    if (!context.mounted) return;
    await showAppSheet<void>(
      context,
      builder: (context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Entrance(
            child: Icon(
              Icons.check_circle_rounded,
              size: 72.sp,
              color: context.colors.success,
            ),
          ),
          const Gap(12),
          Text(l10n.shopThanks, style: AppText.headline),
          const Gap(6),
          Text(
            l10n.shopThanksText,
            textAlign: TextAlign.center,
            style: AppText.body.colored(context.colors.textMuted),
          ),
          const Gap(20),
          AppButton(label: l10n.done, onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
    if (context.mounted) context.pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final total = ref.watch(cartTotalProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.shopCart)),
      body: PageWidth(
        child: AsyncView(
          value: ref.watch(cartProvider),
          isEmpty: (items) => items.isEmpty,
          empty: EmptyView(
            icon: Icons.shopping_cart_outlined,
            title: l10n.shopCartEmpty,
            text: l10n.shopCartEmptyText,
          ),
          builder: (items) => Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: EdgeInsets.all(16.w),
                  itemCount: items.length,
                  separatorBuilder: (_, _) => const Gap(12),
                  itemBuilder: (_, index) => _CartTile(
                    items[index],
                    key: ValueKey(items[index].productId),
                  ),
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.all(16.w),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.shopTotal,
                              style: AppText.subtitle,
                            ),
                          ),
                          Text(
                            total?.text(l10n.localeName) ?? '',
                            style: AppText.title.steadyDigits,
                          ),
                        ],
                      ),
                      const Gap(12),
                      AppButton(
                        label: l10n.shopOrder,
                        onPressed: () => _order(context, ref),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CartTile extends ConsumerWidget {
  const _CartTile(this.item, {super.key});

  final CartItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final actions = ref.read(cartActionsProvider);
    final messenger = ref.read(messengerProvider);

    Future<void> remove() async {
      if (!await messenger.attempt(() => actions.setQuantity(item, 0))) return;
      messenger.undo(l10n.shopRemoved, () => actions.putBack(item));
    }

    return Row(
      children: [
        AppImage(
          item.image,
          width: 56.r,
          height: 56.r,
          borderRadius: context.corners.small,
        ),
        const Gap(12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.name, style: AppText.label),
              const Gap(4),
              Text(
                item.total.text(l10n.localeName),
                style: AppText.body.colored(context.colors.textMuted),
              ),
            ],
          ),
        ),
        // One less than 1 removes it, and the user can take that back.
        QuantityStepper(
          value: item.quantity,
          min: 0,
          onChanged: (value) => value == 0
              ? remove()
              : messenger.attempt(() => actions.setQuantity(item, value)),
        ),
      ],
    );
  }
}
