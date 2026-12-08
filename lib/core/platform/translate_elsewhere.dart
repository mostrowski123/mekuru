import 'package:flutter/services.dart';
import 'package:mekuru/core/platform/capabilities.dart';
import 'package:share_plus/share_plus.dart';

const _textHandoff = MethodChannel('mekuru/text_handoff');

/// Hands [text] to another app to translate, by [textHandoff]. Several apps
/// that process text get a chooser titled [chooserTitle]; the share sheet
/// points at [shareOrigin] on iPad.
///
/// False when no app can take the text. Throws [PlatformException] when the
/// platform fails.
Future<bool> translateElsewhere(
  String text, {
  required String chooserTitle,
  Rect? shareOrigin,
}) async {
  switch (textHandoff) {
    case TextHandoff.shareSheet:
      await SharePlus.instance.share(
        ShareParams(text: text, sharePositionOrigin: shareOrigin),
      );
      return true;
    case TextHandoff.processText:
      return await _textHandoff.invokeMethod<bool>('translateElsewhere', {
            'text': text,
            'chooserTitle': chooserTitle,
          }) ??
          false;
  }
}
