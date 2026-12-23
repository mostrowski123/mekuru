import 'dart:convert';

/// The start of [text] that fits in [maxBytes] of UTF-8, cut between
/// characters. A file name holds 255 bytes, and a kana or kanji takes three.
String cutToBytes(String text, int maxBytes) {
  final kept = StringBuffer();
  var bytes = 0;
  for (final rune in text.runes) {
    bytes += utf8.encode(String.fromCharCode(rune)).length;
    if (bytes > maxBytes) break;
    kept.writeCharCode(rune);
  }
  return kept.toString();
}
