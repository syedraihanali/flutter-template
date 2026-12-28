import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../errors/failure.dart';
import '../logging/log.dart';

/// Opens something outside of the app. Every method throws a [Failure] when no
/// app on the phone can open it, so call them from an `AppButton` or with
/// `messenger.attempt`.
abstract final class Links {
  /// A web page. `example.com` becomes `https://example.com`.
  static Future<void> open(String address, {bool isInsideApp = false}) {
    final text = address.trim();
    final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
    if (uri == null || uri.host.isEmpty || !uri.scheme.startsWith('http')) {
      throw Failure(FailureType.badData, cause: 'Not a web address: $text');
    }
    return _launch(
      uri,
      isInsideApp
          ? LaunchMode.inAppBrowserView
          : LaunchMode.externalApplication,
    );
  }

  static Future<void> email(
    String address, {
    String subject = '',
    String text = '',
  }) => _launch(
    Uri(
      scheme: 'mailto',
      path: address,
      // Uri(queryParameters:) writes spaces as "+", which mail apps show.
      query: [
        if (subject.isNotEmpty) 'subject=${Uri.encodeComponent(subject)}',
        if (text.isNotEmpty) 'body=${Uri.encodeComponent(text)}',
      ].join('&'),
    ),
  );

  static Future<void> call(String number) =>
      _launch(Uri(scheme: 'tel', path: _digits(number)));

  static Future<void> sms(String number, {String text = ''}) => _launch(
    Uri(
      scheme: 'sms',
      path: _digits(number),
      query: text.isEmpty ? null : 'body=${Uri.encodeComponent(text)}',
    ),
  );

  /// A chat in WhatsApp. [number] needs the country code.
  static Future<void> whatsApp(String number, {String text = ''}) => _launch(
    Uri.https('wa.me', _digits(number).replaceAll('+', ''), {
      if (text.isNotEmpty) 'text': text,
    }),
  );

  /// The way to a place, in the map app of the phone.
  static Future<void> directions(double latitude, double longitude) => _launch(
    defaultTargetPlatform == TargetPlatform.iOS
        ? Uri.https('maps.apple.com', '/', {'daddr': '$latitude,$longitude'})
        : Uri.https('www.google.com', '/maps/dir/', {
            'api': '1',
            'destination': '$latitude,$longitude',
          }),
  );

  /// The page of this app in the store.
  static Future<void> openStore({
    required String packageId,
    String appStoreId = '',
  }) => _launch(
    defaultTargetPlatform == TargetPlatform.iOS
        ? Uri.https('apps.apple.com', '/app/id$appStoreId')
        : Uri.https('play.google.com', '/store/apps/details', {
            'id': packageId,
          }),
  );

  static String _digits(String number) =>
      number.replaceAll(RegExp('[^0-9+*#]'), '');

  static Future<void> _launch(
    Uri uri, [
    LaunchMode mode = LaunchMode.externalApplication,
  ]) async {
    try {
      if (await launchUrl(uri, mode: mode)) return;
    } catch (error) {
      Log.w('$uri was not opened', tag: 'links', error: error);
    }
    throw const Failure(FailureType.notFound);
  }
}
