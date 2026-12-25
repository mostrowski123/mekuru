import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/settings/data/models/setting_id.dart';
import 'package:mekuru/features/settings/presentation/widgets/setting_ui.dart';
import 'package:mekuru/features/settings/presentation/widgets/settings_search_results.dart';
import 'package:mekuru/l10n/generated/app_localizations.dart';

void main() {
  List<SettingId> search(
    String query, {
    String language = 'en',
    Set<SettingId> hidden = const {},
  }) => searchSettings(
    query,
    lookupAppLocalizations(Locale(language)),
    isShown: (id) => !hidden.contains(id),
  );

  for (final locale in AppLocalizations.supportedLocales) {
    test('in $locale, every setting is found by its own title', () {
      final l10n = lookupAppLocalizations(locale);
      for (final id in SettingId.values) {
        final title = id.texts(l10n).title;
        final found = searchSettings(title, l10n, isShown: (_) => true);
        expect(found, contains(id), reason: title);
        // Two settings can share a title or its start (Font, Font Size), but
        // nothing that only mentions it comes before it.
        expect(
          found.take(found.indexOf(id)).map((other) {
            return other.texts(l10n).title.toLowerCase();
          }),
          everyElement(contains(title.toLowerCase())),
          reason: title,
        );
      }
    });
  }

  for (final (language, query, id) in [
    // Case, accents, width, kana, spaces and punctuation don't matter.
    ('en', 'FONT SIZE', SettingId.fontSize),
    ('en', 'fontsize', SettingId.fontSize),
    ('en', 'ｆｏｎｔ　ｓｉｚｅ', SettingId.fontSize),
    ('en', 'autobackup', SettingId.autoBackupInterval),
    ('es', 'tamano de fuente', SettingId.fontSize),
    ('es', 'TAMAÑO DE FUENTE', SettingId.fontSize),
    ('es', 'taman\u0303o de fuente', SettingId.fontSize),
    ('ru', 'темная', SettingId.theme),
    ('ru', 'тёмная', SettingId.theme),
    ('ja', 'フリガナ', SettingId.furigana),
    ('ja', 'ﾌﾘｶﾞﾅ', SettingId.furigana),
    ('ja', 'ふぉんと', SettingId.font),
    ('zh', '字体', SettingId.font),
    // A choice of the setting, and words people use for it.
    ('en', 'sepia', SettingId.colorMode),
    ('en', 'mincho', SettingId.font),
    ('en', 'jlpt', SettingId.furigana),
    ('en', '日本語', SettingId.appLanguage),
    ('en', 'dark mode', SettingId.theme),
    ('ja', 'ダークモード', SettingId.theme),
    ('zh', '夜间模式', SettingId.theme),
    ('en', 'text size', SettingId.fontSize),
    // A page that stands for the rows on it.
    ('en', 'deck', SettingId.anki),
    ('en', 'note type', SettingId.anki),
    ('en', 'komga', SettingId.bookServers),
    ('en', 'vocabulary', SettingId.navigationBar),
    // The page's name narrows a word of the setting.
    ('en', 'epub margin', SettingId.horizontalMargin),
    ('en', 'downloads stroke', SettingId.kanjiStrokeOrder),
    // Another language than the app's, when the app's own finds nothing.
    ('ja', 'font', SettingId.fontSize),
    ('en', 'tema', SettingId.theme),
    ('en', 'фуригана', SettingId.furigana),
    ('es', '翻訳', SettingId.sentenceTranslation),
  ]) {
    test('in $language, "$query" finds ${id.name}', () {
      expect(search(query, language: language), contains(id));
    });
  }

  test('titles that start with the query come first, then titles with it', () {
    final found = search('furigana');
    expect(found.take(2), [SettingId.furigana, SettingId.smallKanaFurigana]);
    expect(
      found.indexOf(SettingId.enhancedFurigana),
      lessThan(found.indexOf(SettingId.wanikani)),
    );
  });

  test("the app's own language alone answers when it can", () {
    // Indonesian for "language" is in the title of Hide English Headwords,
    // and in English only in the name of the language.
    expect(
      search('bahasa', language: 'id'),
      contains(SettingId.hideEnglishHeadwords),
    );
    expect(search('bahasa'), [SettingId.appLanguage]);
  });

  test("a page's name lists the page, not every row on it", () {
    final found = search('reader settings');
    expect(found.first, SettingId.readerSettings);
    expect(found, isNot(contains(SettingId.lineSpacing)));
  });

  test('a setting without a row here is not offered', () {
    expect(search('low ram'), contains(SettingId.lowRamMode));
    expect(
      search('low ram', hidden: {SettingId.lowRamMode}),
      isNot(contains(SettingId.lowRamMode)),
    );
  });

  for (final query in ['', '   ', '…', 'xyzzy']) {
    test('"$query" finds nothing', () => expect(search(query), isEmpty));
  }
}
