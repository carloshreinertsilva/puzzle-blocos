import 'package:url_launcher/url_launcher.dart';

/// Apps have no address bar.
void clearUrlQuery() {}

/// Opens [url] in the phone's browser (the privacy policy, from the
/// settings). Before, this did nothing on the phone: the button was dead.
void openExternalUrl(String url) {
  launchUrl(
    Uri.parse(url),
    mode: LaunchMode.externalApplication,
  ).catchError((Object _) => false);
}
