import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/presentation/reader_display_settings_mapper.dart';

void main() {
  group('buildReaderTheme', () {
    test('images can be long-pressed without a callout or a drag', () {
      final theme = buildReaderTheme(settings: const ReaderSettings());
      final imageCss = theme.customCss!['img, svg'] as Map<String, dynamic>;

      expect(imageCss['-webkit-touch-callout'], 'none');
      expect(imageCss['user-select'], 'none');
      expect(imageCss['-webkit-user-select'], 'none');
      expect(imageCss['-webkit-user-drag'], 'none');
    });

    test('the dark page turns black only with pure black on', () {
      const dark = ReaderSettings(colorMode: ColorMode.dark);

      expect(
        buildReaderTheme(settings: dark).backgroundColor,
        const Color(0xFF1A1A1A),
      );
      expect(
        buildReaderTheme(settings: dark, pureBlack: true).backgroundColor,
        Colors.black,
      );
      expect(
        buildReaderTheme(
          settings: const ReaderSettings(),
          pureBlack: true,
        ).backgroundColor,
        Colors.white,
      );
    });

    test('forces high contrast light theme', () {
      final theme = buildReaderTheme(settings: const ReaderSettings());

      expect(theme.foregroundColor, Colors.black);
      expect(theme.customCss, isNotNull);
    });

    test(
      'body CSS includes color but not padding (margins handled separately)',
      () {
        final theme = buildReaderTheme(
          settings: const ReaderSettings(
            horizontalPadding: 16,
            verticalPadding: 32,
          ),
        );
        final bodyCss = theme.customCss!['body'] as Map<String, dynamic>;

        // Margins are now applied via setMargins() / hooks.render in JS,
        // not via the theme CSS, so padding should NOT be in body CSS.
        expect(bodyCss.containsKey('padding-left'), isFalse);
        expect(bodyCss.containsKey('padding-right'), isFalse);
        expect(bodyCss.containsKey('padding-top'), isFalse);
        expect(bodyCss.containsKey('padding-bottom'), isFalse);

        // But color rules should still be present.
        expect(bodyCss['background'], '#FFFFFF !important');
        expect(bodyCss['color'], '#000000 !important');
      },
    );

    test('html CSS includes background and color', () {
      final theme = buildReaderTheme(settings: const ReaderSettings());
      final htmlCss = theme.customCss!['html'] as Map<String, dynamic>;

      expect(htmlCss['background'], '#FFFFFF !important');
      expect(htmlCss['color'], '#000000 !important');
    });

    test('injects writing-mode horizontal-tb when verticalText is false', () {
      final theme = buildReaderTheme(
        settings: const ReaderSettings(verticalText: false),
      );
      final htmlCss = theme.customCss!['html'] as Map<String, dynamic>;
      final bodyCss = theme.customCss!['body'] as Map<String, dynamic>;

      expect(htmlCss['writing-mode'], 'horizontal-tb !important');
      expect(bodyCss['writing-mode'], 'horizontal-tb !important');
    });

    test(
      'injects direction ltr and text-align start when verticalText is false',
      () {
        final theme = buildReaderTheme(
          settings: const ReaderSettings(verticalText: false),
        );
        final htmlCss = theme.customCss!['html'] as Map<String, dynamic>;
        final bodyCss = theme.customCss!['body'] as Map<String, dynamic>;

        expect(htmlCss['direction'], 'ltr !important');
        expect(bodyCss['direction'], 'ltr !important');
        expect(bodyCss['text-align'], 'start !important');
      },
    );

    test(
      'does NOT inject writing-mode, direction, or text-align when verticalText is true',
      () {
        final theme = buildReaderTheme(
          settings: const ReaderSettings(verticalText: true),
        );
        final htmlCss = theme.customCss!['html'] as Map<String, dynamic>;
        final bodyCss = theme.customCss!['body'] as Map<String, dynamic>;

        expect(htmlCss.containsKey('writing-mode'), isFalse);
        expect(bodyCss.containsKey('writing-mode'), isFalse);
        expect(htmlCss.containsKey('direction'), isFalse);
        expect(bodyCss.containsKey('direction'), isFalse);
        expect(bodyCss.containsKey('text-align'), isFalse);
      },
    );

    test('forces writing-mode on descendants when verticalText is false '
        '(InDesign EPUBs declare -epub-writing-mode on inner divs)', () {
      final theme = buildReaderTheme(
        settings: const ReaderSettings(verticalText: false),
      );
      final descendantCss = theme.customCss!['body *'] as Map<String, dynamic>;

      expect(descendantCss['writing-mode'], 'horizontal-tb !important');
    });

    test('does NOT add descendant selector when verticalText is true', () {
      final theme = buildReaderTheme(
        settings: const ReaderSettings(verticalText: true),
      );

      expect(theme.customCss!.containsKey('body *'), isFalse);
    });

    test('disables CJK punctuation compression '
        '(Chromium mis-breaks ruby lines at kinsoku boundaries otherwise)', () {
      final theme = buildReaderTheme(settings: const ReaderSettings());
      final htmlCss = theme.customCss!['html'] as Map<String, dynamic>;
      final bodyCss = theme.customCss!['body'] as Map<String, dynamic>;

      expect(htmlCss['text-spacing-trim'], 'space-all');
      expect(bodyCss['text-spacing-trim'], 'space-all');
    });

    test('turns off WebKit text autosizing '
        '(iPhone pins long paragraphs at an inflated size otherwise)', () {
      final theme = buildReaderTheme(settings: const ReaderSettings());
      final htmlCss = theme.customCss!['html'] as Map<String, dynamic>;
      final bodyCss = theme.customCss!['body'] as Map<String, dynamic>;

      expect(htmlCss['-webkit-text-size-adjust'], '100% !important');
      expect(bodyCss['-webkit-text-size-adjust'], '100% !important');
    });

    test('writing-mode override works with dark color mode', () {
      final theme = buildReaderTheme(
        settings: const ReaderSettings(
          verticalText: false,
          colorMode: ColorMode.dark,
        ),
      );
      final htmlCss = theme.customCss!['html'] as Map<String, dynamic>;

      // Should have both color and writing-mode rules
      expect(htmlCss['writing-mode'], 'horizontal-tb !important');
      expect(htmlCss['background'], contains('!important'));
      expect(htmlCss['color'], contains('!important'));
    });

    test('book default leaves the EPUB fonts alone', () {
      final theme = buildReaderTheme(settings: const ReaderSettings());
      final bodyCss = theme.customCss!['body'] as Map<String, dynamic>;

      expect(bodyCss.containsKey('font-family'), isFalse);
      expect(theme.customCss!.containsKey('body *'), isFalse);
    });

    test('a chosen font overrides body and every descendant', () {
      final theme = buildReaderTheme(
        settings: const ReaderSettings(fontFamily: ReaderFontFamily.mincho),
      );
      final bodyCss = theme.customCss!['body'] as Map<String, dynamic>;
      final descendantCss = theme.customCss!['body *'] as Map<String, dynamic>;

      expect(
        bodyCss['font-family'],
        '"Hiragino Mincho ProN", serif !important',
      );
      expect(descendantCss['font-family'], bodyCss['font-family']);
    });

    test('font and horizontal-text overrides share the descendant rule', () {
      final theme = buildReaderTheme(
        settings: const ReaderSettings(
          verticalText: false,
          fontFamily: ReaderFontFamily.gothic,
        ),
      );
      final descendantCss = theme.customCss!['body *'] as Map<String, dynamic>;

      expect(descendantCss['writing-mode'], 'horizontal-tb !important');
      expect(
        descendantCss['font-family'],
        '"Hiragino Sans", sans-serif !important',
      );
    });

    test('an added font is named first, serif after it', () {
      final theme = buildReaderTheme(
        settings: const ReaderSettings(
          fontFamily: ReaderFontFamily.custom,
          customFontFile: 'Mine.ttf',
        ),
        userFontFamily: 'mekuru-user-font-3',
      );
      final bodyCss = theme.customCss!['body'] as Map<String, dynamic>;
      final descendantCss = theme.customCss!['body *'] as Map<String, dynamic>;
      const expected = '"mekuru-user-font-3", serif !important';
      expect(bodyCss['font-family'], expected);
      expect(descendantCss['font-family'], expected);
    });

    test('an added font that was not sent leaves the book fonts alone', () {
      // The reader passes no family when the file is missing or unreadable.
      final theme = buildReaderTheme(
        settings: const ReaderSettings(
          fontFamily: ReaderFontFamily.custom,
          customFontFile: 'Gone.ttf',
        ),
      );
      final bodyCss = theme.customCss!['body'] as Map<String, dynamic>;
      expect(bodyCss.containsKey('font-family'), isFalse);
      expect(theme.customCss!.containsKey('body *'), isFalse);
    });

    test('a family left over from an added font is ignored for Mincho', () {
      final theme = buildReaderTheme(
        settings: const ReaderSettings(fontFamily: ReaderFontFamily.mincho),
        userFontFamily: 'mekuru-user-font-1',
      );
      final bodyCss = theme.customCss!['body'] as Map<String, dynamic>;
      expect(bodyCss['font-family'], contains('Hiragino Mincho ProN'));
    });
  });
}
