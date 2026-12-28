import '../../../core/core.dart';
import '../../../core/data.dart' show responseCacheProvider;
import '../model/product.dart';

final productSearchProvider = NotifierProvider<ProductSearch, String>(
  ProductSearch.new,
);

class ProductSearch extends Notifier<String> {
  @override
  String build() => '';

  void search(String text) => state = text;
}

/// The products that fit to the search.
final productsProvider =
    AsyncNotifierProvider<ProductsController, Paged<Product>>(
      ProductsController.new,
    );

class ProductsController extends PagedNotifier<Product> {
  @override
  Future<Paged<Product>> build() {
    ref.watch(productSearchProvider);
    return super.build();
  }

  @override
  Future<PageResult<Product>> loadPage(int page, String? cursor) async {
    final search = ref.read(productSearchProvider);
    Future<Json> download() => ref
        .read(apiClientProvider)
        .get('/products', query: {'page': page, 'search': search.orNull});
    // Only the normal list is kept for the time without internet.
    final json = search.isEmpty
        ? await ref
              .read(responseCacheProvider)
              .loadOrSaved('products-$page', download)
        : await download();
    return PageResult(
      json.getList('data', Product.fromJson),
      hasMore: json.getBool('has_more'),
    );
  }
}

/// One product, also when the page was opened with a link.
final productProvider = FutureProvider.autoDispose.family<Product, String>((
  ref,
  id,
) async {
  final json = await ref
      .watch(responseCacheProvider)
      .loadOrSaved(
        'product-$id',
        () => ref.read(apiClientProvider).get('/products/$id'),
      );
  return Product.fromJson(json.getMapOrNull('data') ?? json);
});
