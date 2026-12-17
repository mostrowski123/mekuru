import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens [uri] in the browser, or in the app that handles it. False when
/// nothing on the device could.
///
/// It does not ask `canLaunchUrl` first: Android lets an app see only the
/// browsers its manifest's `<queries>` reach, so that check answers no for a
/// link that opens.
Future<bool> openWebLink(Uri uri) async {
  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on PlatformException {
    // How Android says that nothing opens it.
    return false;
  }
}
