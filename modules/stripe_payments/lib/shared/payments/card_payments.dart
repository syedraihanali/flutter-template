import 'package:flutter/material.dart' show ThemeMode;
import 'package:flutter_stripe/flutter_stripe.dart' hide Card;

import '../../core/core.dart';
import '../../core/theme/theme_controller.dart';

final cardPaymentsProvider = Provider<CardPayments>(
  (ref) => StripePayments(ref),
);

/// Lets the user pay an order. The page of Stripe asks for the card, so no card
/// number ever touches this app.
abstract interface class CardPayments {
  /// True when the user paid, false when they closed the page. The server
  /// decides if the money has arrived, so ask it for the state of the order.
  Future<bool> pay({required String orderId});
}

final class StripePayments implements CardPayments {
  StripePayments(this._ref);

  static const String _key = String.fromEnvironment('STRIPE_KEY');
  static const String _merchantId = String.fromEnvironment(
    'STRIPE_MERCHANT_ID',
  );

  final Ref _ref;

  @override
  Future<bool> pay({required String orderId}) async {
    if (_key.isEmpty) {
      throw const Failure(FailureType.noServer, cause: 'STRIPE_KEY is missing');
    }
    Stripe.publishableKey = _key;
    Stripe.merchantIdentifier = _merchantId.orNull;
    await Stripe.instance.applySettings();

    // The amount is never sent. The server knows what the order costs.
    final json = await _ref
        .read(apiClientProvider)
        .post(
          '/payments',
          data: {'order_id': orderId},
          idempotencyKey: 'payment-$orderId',
        );
    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          merchantDisplayName: _ref.read(appSetupProvider).info.name,
          paymentIntentClientSecret: json.requireString('client_secret'),
          customerId: json.getStringOrNull('customer'),
          customerSessionClientSecret: json.getStringOrNull('customer_session'),
          style: ThemeMode.values.byName(_ref.read(themeProvider).mode.name),
        ),
      );
      await Stripe.instance.presentPaymentSheet();
      return true;
    } on StripeException catch (error) {
      if (error.error.code == FailureCode.Canceled) return false;
      throw Failure(
        FailureType.validation,
        // Stripe writes it for the user, in their language.
        serverMessage: error.error.localizedMessage,
        cause: error,
      );
    }
  }
}
