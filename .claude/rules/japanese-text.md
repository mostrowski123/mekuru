---
paths:
  - "lib/features/dictionary/**"
  - "lib/features/reader/data/services/{mecab,compound,deinflection,furigana}*.dart"
  - "lib/core/database/**"
  - "lib/shared/theme/**"
  - "lib/shared/widgets/{furigana_text,structured_glossary_view,grouped_dictionary_entry_card,pitch_accent_diagram}.dart"
  - "test/*dictionary*"
  - "test/shared/japanese_text_locale_test.dart"
---

# Japanese text pipeline

- **MeCab**: singleton at `MecabService.instance`, initialized in `main.dart`. IPADIC is bundled at `assets/ipadic/` and copied to the app documents directory on first launch. UniDic-lite is an optional user **download**: `init()` always starts on IPADIC, then a background upgrade swaps in UniDic-lite and silently stays on IPADIC if that fails.
- **Compound words**: greedy longest match up to 5 tokens (`maxTokenSpan = 5`) against the *enabled* dictionary set.
- **Dictionary queries**: always join `DictionaryMetas` and filter by `isEnabled`. Disabled dictionaries must never surface results, frequency ranks included.
- **Glossaries**: stored as raw JSON strings in Drift, with no type converters. Parse on read.
- **`searchText`**: lowercased plain-text projection of `glossaries` that FTS tokenizes. Any writer that updates `glossaries` must refresh `searchText` too.
- **Glossary FTS**: `dictionary_entries_fts` (FTS5) is synced by triggers built from a single DDL map in `database_provider.dart`. The two creation paths (open-time ensure, bulk import) must never construct different triggers.
- **Kanji glyph forms**: Chinese and Japanese fonts draw some shared kanji differently (直, 骨, 角). Every theme text style is `japaneseTextStyle` (`lib/shared/theme/app_theme.dart`): locale `ja`, plus on Android the bundled Noto Sans JP subset first, because Xiaomi, OnePlus and Oppo system fonts hold every kanji in its Chinese form and ignore the locale. A bare `RichText` or `TextPainter` skips the theme and must start from `japaneseTextStyle`; `test/shared/japanese_text_locale_test.dart` fails on one that doesn't.
- In the reader, a section that declares no language gets the book's language, else `ja`. A declared one is kept, so Chinese books stay Chinese (`tagSectionLanguage` in `reader_bridge.js`).
