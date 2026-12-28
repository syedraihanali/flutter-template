import '../../../../core/ui.dart';
import '../../model/product.dart';

/// The price, and the old one crossed out next to it.
class PriceText extends StatelessWidget {
  const PriceText(this.product, {this.style, super.key});

  final Product product;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final language = context.l10n.localeName;
    final colors = context.colors;
    final isOnSale = product.oldPrice != null;
    return Wrap(
      spacing: 8.w,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          product.price.text(language),
          style: (style ?? AppText.subtitle).colored(
            isOnSale ? colors.danger : colors.text,
          ),
        ),
        if (product.oldPrice case final oldPrice?)
          Text(
            oldPrice.text(language),
            style: AppText.caption
                .colored(colors.textMuted)
                .copyWith(decoration: TextDecoration.lineThrough),
          ),
      ],
    );
  }
}
