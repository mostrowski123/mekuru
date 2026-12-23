# Translation Workflow

Mekuru uses Flutter's native ARB-based localization pipeline.

## Source Of Truth

- English source strings live in `lib/l10n/app_en.arb`
- Translated strings live alongside them in `lib/l10n/app_es.arb`, `lib/l10n/app_id.arb`, `lib/l10n/app_ja.arb`, `lib/l10n/app_ru.arb`, and `lib/l10n/app_zh_Hans.arb`
- Generated Dart localization files live in `lib/l10n/generated/`
- `lib/l10n/app_zh.arb` mirrors `lib/l10n/app_zh_Hans.arb` as Flutter's required base fallback for Simplified Chinese

## Adding Or Updating Translations

1. Add or update English strings in `lib/l10n/app_en.arb`
2. Update the translated ARB files directly in git, either manually or with the coding agent
3. Copy `lib/l10n/app_zh_Hans.arb` to `lib/l10n/app_zh.arb` and change `@@locale` in the copy to `zh`
4. Run `flutter gen-l10n`
5. Run `flutter analyze`
6. Run `flutter test`
7. Commit the ARB changes and regenerated localization output together

## Adding A New Locale

1. Add a new `app_<locale>.arb` file under `lib/l10n/`
2. Add the locale to `AppLanguage` (`app_settings_storage.dart`), its name to Settings (`settings_screen.dart` and a `settingsAppLanguage…` key in every ARB file), and to the tests
3. Add it to `CFBundleLocalizations` in `ios/Runner/Info.plist`
4. Translate the Android notification strings: `strings.xml` in `android/app/src/main/res/` and in `packages/local_manga_ocr/android/src/main/res/`
5. Add it to sentence translation: `translationTargetFor`, the Mozilla models and Gemma's language names. A language Mozilla has no model for stays on English
6. For Flutter script-code locales, prefer Flutter-compatible locale codes such as `zh_Hans`
7. If you add `zh_Hans`, also keep `app_zh.arb` in sync as the base fallback file
8. Run `flutter gen-l10n`
9. Run `flutter analyze`
10. Run `flutter test`

Flutter treats the plural case `=1` as `one`. In languages where `one` also covers 21, 31 and so on, such as Russian, use `one` with the number in the text and never `=1`.
`MaterialApp.supportedLocales` is generated from committed ARB files, so new locales become available at runtime once their ARB files are present.

## Validation

- `l10n.yaml` writes untranslated keys to `build/untranslated_messages.json`
- Keep ARB resource attributes up to date so placeholders and descriptions stay accurate
- Review translation changes in git like any other source change

## Optional Editing Helpers

No extra translation platform is required for this repo.

- `i18n Ally` can make key lookup and ARB editing easier inside the editor
- Desktop editors such as BabelEdit or Lyrebird are optional convenience tools if you want a visual ARB editor later
