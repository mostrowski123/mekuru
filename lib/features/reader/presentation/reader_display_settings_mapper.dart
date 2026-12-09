import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';

/// Theme data for the custom EPUB viewer.
class ReaderTheme {
  final Color foregroundColor;
  final Color backgroundColor;
  final Map<String, dynamic>? customCss;

  const ReaderTheme({
    required this.foregroundColor,
    required this.backgroundColor,
    this.customCss,
  });
}

/// [userFontFamily] is the family the reader registered the added font
/// under; null when no font was sent (file missing or unreadable), which
/// leaves the book's own fonts.
/// [pureBlack] (the app's pure black setting) makes the dark page black.
ReaderTheme buildReaderTheme({
  required ReaderSettings settings,
  String? userFontFamily,
  bool pureBlack = false,
}) {
  // Note: margins are handled separately via setMargins() in reader_bridge.js
  // by applying padding to the .epub-container div. epub.js Stage.size()
  // automatically subtracts container padding from layout dimensions.

  final Color bgColor;
  final Color fgColor;

  switch (settings.colorMode) {
    case ColorMode.sepia:
      const sepiaBg = Color(0xFFF5E6C8);
      const sepiaFg = Color(0xFF5B4636);
      bgColor = Color.lerp(Colors.white, sepiaBg, settings.sepiaIntensity)!;
      fgColor = Color.lerp(Colors.black, sepiaFg, settings.sepiaIntensity)!;
    case ColorMode.dark:
      bgColor = pureBlack ? Colors.black : const Color(0xFF1A1A1A);
      fgColor = const Color(0xFFE0E0E0);
    case ColorMode.normal:
      bgColor = Colors.white;
      fgColor = Colors.black;
  }

  String colorToHex(Color c) {
    final r = (c.r * 255.0).round().clamp(0, 255);
    final g = (c.g * 255.0).round().clamp(0, 255);
    final b = (c.b * 255.0).round().clamp(0, 255);
    return '#${r.toRadixString(16).padLeft(2, '0').toUpperCase()}'
        '${g.toRadixString(16).padLeft(2, '0').toUpperCase()}'
        '${b.toRadixString(16).padLeft(2, '0').toUpperCase()}';
  }

  final bgHex = colorToHex(bgColor);
  final fgHex = colorToHex(fgColor);
  // 4.5:1 or better on each theme's page, sepia included.
  final linkHex = colorToHex(
    settings.colorMode == ColorMode.dark
        ? Colors.blue.shade300
        : Colors.blue.shade800,
  );

  // Disable CJK punctuation compression (full-width commas, periods, and
  // corner brackets, like classic Japanese typesetting). Chromium's default
  // compression miscounts line capacity on lines that contain <ruby>: when
  // the natural break lands on a kinsoku boundary (e.g. kana followed by a
  // closing bracket), the breaker falls back to the ruby boundary instead,
  // and justification stretches the short line into visibly spaced-out kana.
  // Inherited, so setting the roots covers all content; a no-op for non-CJK
  // text and for WebViews without text-spacing-trim support.
  const textSpacingTrim = 'space-all';

  // iPhone WebKit "autosizes" text in blocks much wider than the screen, and
  // a paginated section is one such block: long paragraphs get pinned at an
  // inflated size and ignore the font-size setting while short ones follow
  // it. 100% turns that off. Inherited, so the roots cover all content; a
  // no-op on Android, where the WebView does not autosize.
  const textSizeAdjust = '100% !important';

  final Map<String, dynamic> htmlCss = {
    'background': '$bgHex !important',
    'color': '$fgHex !important',
    'text-spacing-trim': textSpacingTrim,
    '-webkit-text-size-adjust': textSizeAdjust,
  };
  final Map<String, dynamic> bodyCss = {
    'background': '$bgHex !important',
    'color': '$fgHex !important',
    'text-spacing-trim': textSpacingTrim,
    '-webkit-text-size-adjust': textSizeAdjust,
  };

  // With vertical text off, the bridge gives the root and the body
  // horizontal text before each section is laid out (writingModeOverride).
  // The theme covers the rest: descendants, since InDesign-exported EPUBs
  // (e.g. JGR Sakura) declare `-epub-writing-mode: vertical-rl` directly on
  // inner divs, and direction and text-align, which Japanese EPUBs set for
  // right-to-left vertical layout and which right-justify horizontal text.
  final Map<String, dynamic> descendantCss = {};
  if (!settings.verticalText) {
    htmlCss['direction'] = 'ltr !important';
    bodyCss['direction'] = 'ltr !important';
    bodyCss['text-align'] = 'start !important';
    descendantCss['writing-mode'] = 'horizontal-tb !important';
  }

  // Spacing chosen over the book's own, on everything but furigana (rt, rp):
  // the ruby keeps its own spacing so it stays over its kanji.
  final letterSpaced = settings.letterSpacing > 0;
  final spacingCss = <String, dynamic>{
    if (settings.lineHeight != kBookLineHeight)
      'line-height': '${settings.lineHeight.toStringAsFixed(1)} !important',
    if (letterSpaced)
      'letter-spacing':
          '${settings.letterSpacing.toStringAsFixed(2)}em !important',
  };

  // Descendants too: Japanese EPUBs often set fonts on their own classes.
  final fontFamily = _fontFamilyCss(settings.fontFamily, userFontFamily);
  if (fontFamily != null) {
    bodyCss['font-family'] = '$fontFamily !important';
    descendantCss['font-family'] = '$fontFamily !important';
  }

  return ReaderTheme(
    foregroundColor: fgColor,
    backgroundColor: bgColor,
    customCss: {
      'html': htmlCss,
      'body': bodyCss,
      if (descendantCss.isNotEmpty) 'body *': descendantCss,
      if (spacingCss.isNotEmpty) 'body, body :not(rt):not(rp)': spacingCss,
      if (letterSpaced) 'rt, rp': {'letter-spacing': 'normal !important'},
      'p': {'color': '$fgHex !important'},
      'span': {'color': '$fgHex !important'},
      'a': {
        'color': '$linkHex !important',
        'text-decoration': 'underline !important',
      },
      // A long press on an image opens the zoom viewer: no system callout
      // (iOS) or image drag (Android) in its way.
      'img, svg': {
        '-webkit-touch-callout': 'none',
        'user-select': 'none',
        '-webkit-user-select': 'none',
        '-webkit-user-drag': 'none',
      },
    },
  );
}

/// iOS has the Hiragino faces. Android has no font by those names, so the
/// generic family decides: Chromium falls back to Noto Serif CJK or Noto
/// Sans CJK for Japanese text (sans where the device has no serif CJK font).
String? _fontFamilyCss(ReaderFontFamily family, String? userFontFamily) =>
    switch (family) {
      ReaderFontFamily.book => null,
      ReaderFontFamily.mincho => '"Hiragino Mincho ProN", serif',
      ReaderFontFamily.gothic => '"Hiragino Sans", sans-serif',
      // serif fills in what the added font lacks (Latin in a Japanese font).
      ReaderFontFamily.custom =>
        userFontFamily == null ? null : '"$userFontFamily", serif',
    };
