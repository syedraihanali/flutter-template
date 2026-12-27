import 'dart:developer';
import 'package:url_launcher/url_launcher.dart';
import '../common_widgets/custom_toast.dart';

/// Opens a link outside the app: a website, `mailto:info@acme.com`,
/// `tel:+123456` or `sms:+123456`. Shows a message when nothing can open it.
///
/// Never use `App-Prefs:` or `prefs:` links, Apple rejects them.
Future<bool> urlLunch(String url) async {
  final String link = url.trim();
  try {
    final Uri uri = Uri.parse(link);
    if (link.isNotEmpty &&
        await launchUrl(
          uri.hasScheme ? uri : Uri.parse("https://$link"),
          mode: LaunchMode.externalApplication,
        )) {
      return true;
    }
  } catch (error) {
    log("urlLunch $link: $error");
  }
  customToastMessage("Error", "This link could not be opened.");
  return false;
}
