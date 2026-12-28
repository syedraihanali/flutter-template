import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

import '../../core/core.dart';

/// What this app sells. The ids are the ones of the stores.
abstract final class StoreProducts {
  static const String premium = 'premium_yearly';
  static const Set<String> ids = {premium};

  /// Used up and bought again, such as coins.
  static const Set<String> consumables = {};
}

/// The products with their price in the currency of the user. Always show
/// `product.price` and never a price of your own.
final storeProductsProvider = FutureProvider<List<ProductDetails>>((ref) async {
  final store = InAppPurchase.instance;
  if (!await store.isAvailable()) return const [];
  final response = await store.queryProductDetails(StoreProducts.ids);
  if (response.notFoundIDs.isNotEmpty) {
    Log.w('Not in the store: ${response.notFoundIDs}', tag: 'purchases');
  }
  return response.productDetails;
});

/// What the user owns. Watch it to unlock something:
/// `ref.watch(purchasesProvider).contains(StoreProducts.premium)`.
///
/// Read it once in `onStart` of your feature: a purchase can also arrive later,
/// for example when a parent has to agree.
final purchasesProvider = NotifierProvider<PurchasesController, Set<String>>(
  PurchasesController.new,
);

class PurchasesController extends Notifier<Set<String>> {
  /// Also known without internet.
  static const Pref<List<String>> _owned = Pref('owned_products', []);

  @override
  Set<String> build() {
    final subscription = InAppPurchase.instance.purchaseStream.listen(
      (purchases) => unawaited(_receive(purchases)),
      onError: (Object error, StackTrace stackTrace) =>
          ErrorReporting.report(error, stackTrace, reason: 'Purchases'),
    );
    ref.onDispose(subscription.cancel);
    return ref.watch(keyValueStoreProvider).read(_owned).toSet();
  }

  /// Opens the page of the store. The result arrives in this provider.
  Future<void> buy(ProductDetails product) {
    final param = PurchaseParam(
      productDetails: product,
      // Lets the server connect the purchase with the user.
      applicationUserName: ref.read(sessionProvider).userId,
    );
    return StoreProducts.consumables.contains(product.id)
        ? InAppPurchase.instance.buyConsumable(purchaseParam: param)
        : InAppPurchase.instance.buyNonConsumable(purchaseParam: param);
  }

  /// Brings back what was bought on another phone.
  Future<void> restore() => InAppPurchase.instance.restorePurchases();

  Future<void> _receive(List<PurchaseDetails> purchases) async {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          break; // comes again when it is decided
        case PurchaseStatus.canceled || PurchaseStatus.error:
          if (purchase.status == PurchaseStatus.error) {
            Log.w('Not bought', tag: 'purchases', error: purchase.error);
          }
          await _finish(purchase);
        case PurchaseStatus.purchased || PurchaseStatus.restored:
          await _unlock(purchase);
      }
    }
  }

  Future<void> _unlock(PurchaseDetails purchase) async {
    try {
      await ref
          .read(apiClientProvider)
          .post(
            '/purchases',
            data: {
              'product_id': purchase.productID,
              'store': defaultTargetPlatform.name,
              'receipt': purchase.verificationData.serverVerificationData,
            },
            idempotencyKey: purchase.purchaseID,
          );
    } catch (error, stackTrace) {
      // Not finished on purpose. The store then delivers it again at the next
      // start, so nobody pays for nothing.
      ErrorReporting.report(error, stackTrace, reason: 'Purchase not checked');
      return;
    }
    if (!StoreProducts.consumables.contains(purchase.productID)) {
      state = {...state, purchase.productID};
      await ref.read(keyValueStoreProvider).write(_owned, state.toList());
    }
    ref.read(eventsProvider).emit('purchased', {'product': purchase.productID});
    await _finish(purchase);
  }

  Future<void> _finish(PurchaseDetails purchase) async {
    if (purchase.pendingCompletePurchase) {
      await InAppPurchase.instance.completePurchase(purchase);
    }
  }
}
