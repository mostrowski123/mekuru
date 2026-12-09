import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/data/services/reader_settings_storage.dart';
import 'package:mekuru/features/reader/presentation/reader_display_settings_mapper.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _spacingSelector = 'body, body :not(rt):not(rp)';

void main() {
  group('spacing in the reader theme', () {
    test("the book keeps its own spacing by default", () {
      final css = buildReaderTheme(settings: const ReaderSettings()).customCss!;
      expect(css.containsKey(_spacingSelector), isFalse);
      expect(css.containsKey('rt, rp'), isFalse);
    });

    test('line spacing applies to the text, not to furigana', () {
      final css = buildReaderTheme(
        settings: const ReaderSettings(lineHeight: 1.8),
      ).customCss!;
      expect(css[_spacingSelector], {'line-height': '1.8 !important'});
      expect(css.containsKey('rt, rp'), isFalse);
    });

    test('letter spacing leaves furigana unspaced', () {
      final css = buildReaderTheme(
        settings: const ReaderSettings(letterSpacing: 0.1),
      ).customCss!;
      expect(css[_spacingSelector], {'letter-spacing': '0.10em !important'});
      expect(css['rt, rp'], {'letter-spacing': 'normal !important'});
    });
  });

  group('SharedPreferencesReaderSettingsStorage - spacing', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('saves both and reloads them', () async {
      final storage = SharedPreferencesReaderSettingsStorage();
      await storage.save(
        const ReaderSettings(lineHeight: 2.0, letterSpacing: 0.05),
      );

      final loaded = await storage.load();
      expect(loaded!.lineHeight, 2.0);
      expect(loaded.letterSpacing, 0.05);
    });

    test(
      "installs that predate the keys keep the book's own spacing",
      () async {
        SharedPreferences.setMockInitialValues({'reader.font_size': 24.0});

        final loaded = await SharedPreferencesReaderSettingsStorage().load();
        expect(loaded!.lineHeight, kBookLineHeight);
        expect(loaded.letterSpacing, 0);
      },
    );

    test('a stored value out of range comes back within it', () async {
      SharedPreferences.setMockInitialValues({
        'reader.line_height': 0.0,
        'reader.letter_spacing': 3.0,
      });

      final loaded = await SharedPreferencesReaderSettingsStorage().load();
      expect(loaded!.lineHeight, kBookLineHeight);
      expect(loaded.letterSpacing, kMaxReaderLetterSpacing);
    });
  });
}
