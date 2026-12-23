<p align="center">
  <img src="docs/icon.png" alt="Mekuru" width="96" height="96">
</p>

# Mekuru - Japanese EPUB and Manga Reader

[![License: AGPL v3](https://img.shields.io/badge/License-AGPL_v3-blue.svg)](https://www.gnu.org/licenses/agpl-3.0)

Mekuru is a Japanese-first EPUB and manga reader for Android and iOS, built with Flutter for language learners and native readers. It combines vertical EPUB reading, Mokuro, CBZ and CBR manga support, offline dictionaries, and vocabulary tools in one app.

<p align="center">
  <img src="docs/documentation/screenshots/library-screen-imported-books-and-manga.jpg" alt="Library" width="200">
  <img src="docs/documentation/screenshots/epub-reader-navigation-view.jpg" alt="EPUB Reader" width="200">
  <img src="docs/documentation/screenshots/dictionary-lookup-grouped-results.jpg" alt="Dictionary Lookup" width="200">
  <img src="docs/documentation/screenshots/manga-reader-spread-settings.jpg" alt="Manga Reader" width="200">
</p>

**[Homepage](https://mekuru.matthew.moe/)** | **[Documentation](https://mekuru.matthew.moe/documentation/)** | **[Google Play](https://play.google.com/store/apps/details?id=moe.matthew.mekuru)** | **[App Store](https://apps.apple.com/us/app/mekuru-japanese-manga-reader/id6814013845)**

## Install

### Android

<a href="https://play.google.com/store/apps/details?id=moe.matthew.mekuru">
  <img alt="Get it on Google Play" src="https://play.google.com/intl/en_us/badges/static/images/badges/en_badge_web_generic.png" width="200">
</a>

Signed APKs are also available on [GitHub Releases](https://github.com/mostrowski123/mekuru/releases).

### iOS

<a href="https://apps.apple.com/us/app/mekuru-japanese-manga-reader/id6814013845">
  <img alt="Download on the App Store" src="https://toolbox.marketingtools.apple.com/api/v2/badges/download-on-the-app-store/black/en-us" height="52">
</a>

Mekuru needs iOS 26 or iPadOS 26, or newer.

### Android Beta Testing

To get early access to updates before they reach the public listing:

1. Join [mekuru-testing-group](https://groups.google.com/g/mekuru-testing-group).
2. Open the [Google Play testing page](https://play.google.com/apps/testing/moe.matthew.mekuru).
3. Install or update Mekuru from that page.

### Parallel Build (side-by-side test install)

Every GitHub release also includes a second installable APK, `app-parallel-release.apk`, which uses the package id `moe.matthew.mekuru.parallel` and is labelled "Mekuru Parallel" in the launcher. It installs alongside the Play Store build without touching its data, so you can try a release candidate without risking your stable library.

- **Install**: download `app-parallel-release.apk` from the latest [GitHub release](https://github.com/mostrowski123/mekuru/releases) and open it on your device. You may need to allow installs from unknown sources. A separate "Mekuru Parallel" icon will appear in the launcher.
- **Data isolation**: the parallel build has its own library, dictionaries, bookmarks, and settings — independent of the Play Store install. Use the in-app backup/restore feature to move data between them.
- **Limitation**: Pro and OCR features that round-trip the server may fail in the parallel build because Play Integrity attestation only succeeds for Play Store installs. The same constraint applies to the regular sideloaded GitHub APK.

## Features

- **EPUB Reader**: Vertical or horizontal text, paged or scroll view, two pages side by side on wide screens, RTL or LTR page flow, Mincho or Gothic fonts, search inside the book, full-screen pictures, automatic progress restore, bookmarks, and per-book reader settings
- **Manga Reader**: Mokuro, CBZ/ZIP and CBR/RAR support with single-page, spread, and scroll modes, two-page spread detection, and a choice of page backgrounds; archives with `.mokuro` data inside or next to them get tap-to-lookup on import
- **Manga OCR**: On-device recognition that runs offline (Android: manga-ocr and Comic Text Detector, models downloaded separately; iOS: Apple's text recognition, plus an optional manga-ocr model pack) or a self-hosted OCR server — scan the visible page from the reader or a whole manga from the library (Pro)
- **Manga Tools**: Convert image-only EPUBs into manga, and export any manga as a CBZ with its OCR data embedded
- **PDF Import**: Text PDFs keep tappable text, and any PDF its table of contents; scanned PDFs open as page images that on-device OCR can read, with the NDL text-line model for the long lines of scanned graded readers
- **Open From Other Apps**: Open or share EPUB, PDF, CBZ/ZIP and CBR/RAR files into Mekuru from a file manager, browser or chat
- **Free Books**: Browse and download over 17,000 Aozora Bunko classics and 140 Tadoku graded readers inside the app, sorted and filtered by estimated JLPT level, length and genre
- **Offline Dictionaries**: A one-tap starter pack (Jitendex plus JPDB frequency data), built-in downloads such as JMdict, KANJIDIC, and KanjiVG, a catalog of more (Wiktionary, JMnedict names, JMdict and KANJIDIC in other languages), and import of Yomitan ZIPs or Yomitan collection JSON backups, with structured-content definitions and images
- **Smart Japanese Lookups**: MeCab-powered tokenization, compound-word matching, pitch accents, stroke-order diagrams, frequency data, and your own definitions next to the dictionary's
- **Word Audio**: Hear a looked-up word read aloud by an AI voice, one word at a time or from an optional offline pack
- **Kanji Search**: Find a kanji you can't type by its radicals, or by drawing it
- **Sentence Translation**: Translate the sentence around a looked-up word on the device, into the app's language: Mozilla's Firefox Translations engine on Android (plus an optional High quality Gemma model), Apple's Translation framework on iOS; or send the sentence to another translation app
- **Vocabulary Workflow**: Save words with sentence context, browse saved terms and every word you looked up, export CSV for Anki, or send cards directly to AnkiDroid on Android, or to AnkiMobile or Anki on a computer (AnkiConnect) on iOS
- **Furigana**: Per-book display modes — off, book default, all kanji, only kanji above a chosen JLPT level, or only kanji you have not yet learned on WaniKani (applies to publisher-authored ruby too) — plus EPUB export with generated furigana baked in
- **WaniKani Integration**: Link your account with an API token and hide furigana for kanji at or above the SRS stage you choose
- **Book Server Sync**: Browse and download books from self-hosted Komga or Kavita servers, link copies you already have, and keep reading progress in sync both ways; downloads keep running in the background, and self-signed certificates can be accepted
- **Library Collections**: iOS-style folder tiles with drag-to-reorder, folder edit mode, and multi-select batch add
- **Reading Stats**: A Reading stats screen in the You tab with an activity heatmap, reading time, characters read, lookup rate, and vocabulary growth
- **Backup & Restore**: Small reading-data backups (settings, vocabulary, bookmarks, collections, per-book settings, reading history) with optional auto-backup, plus a full backup that packs the whole library into one zip for moving to a new phone
- **Reader Customization**: Themes, a pure black dark theme, color modes, margins, swipe sensitivity, an animations switch for e-ink displays, and other reader controls
- **Low RAM Mode** (Android): Uses less memory on e-ink readers and devices with 4 GB of RAM or less
- **Optional Pro Upgrade**: A one-time purchase through Google Play or the App Store that unlocks book highlights, manga auto-crop, on-device manga OCR, and custom-server OCR support for remote manga OCR

## Pro Features

Mekuru is free and open source. The optional one-time Pro upgrade (Google Play on Android, the App Store on iOS) unlocks:

- Book highlights
- Manga auto-crop
- On-device manga OCR (on Android the models download for free and **Test device speed** on the Pro screen shows how fast your phone is before you buy; on iOS it uses Apple's text recognition)
- Custom-server OCR support for remote manga OCR

Remote OCR requires your own OCR endpoint. See the [custom server guide](docs/documentation/manga/custom-server.md) for setup details.

## Roadmap

- Vocabulary sync across devices (reading progress already syncs through Komga and Kavita)

## Technology Stack

- **Framework**: [Flutter](https://flutter.dev/) with Dart
- **State Management**: [Riverpod](https://riverpod.dev/)
- **Database**: [Drift](https://drift.simonbinder.eu/) over SQLite
- **Reader Rendering**: [epub.js](https://github.com/futurepress/epub.js) bridged through [InAppWebView](https://pub.dev/packages/flutter_inappwebview)
- **Japanese Analysis**: [mecab_for_flutter](https://pub.dev/packages/mecab_for_flutter) for tokenization and word boundary detection
- **On-device OCR**: Android: [ONNX Runtime](https://onnxruntime.ai/) and OpenCV DNN in the `packages/local_manga_ocr` plugin, running manga-ocr and Comic Text Detector. iOS: Apple Vision finds the text, and manga-ocr on ONNX Runtime reads it when the model pack is installed
- **Backend Services**: Firebase Auth plus optional TypeScript Firebase Functions for OCR-related services

## Getting Started

### Prerequisites

- Flutter 3.50.2, the version CI builds with (Dart 3.13 or newer)
- Android SDK plus a connected Android device or emulator
- For iOS: a Mac with Xcode 26 and CocoaPods, plus an iOS 26 simulator or device
- Node.js 22 if you plan to work on the optional `functions/` backend

Mekuru is on Google Play and the App Store. Platform integrations differ: Android uses Google Play billing and AnkiDroid, iOS uses StoreKit and AnkiMobile or AnkiConnect.

### Installation

```bash
git clone https://github.com/mostrowski123/mekuru.git
cd mekuru

flutter pub get

# Generates lib/config/environment_config.dart, which a fresh clone lacks
dart run environment_config:generate

# Generates the Drift database code
dart run build_runner build --delete-conflicting-outputs

flutter run
```

### Common Development Commands

```bash
flutter analyze
flutter test
dart run build_runner watch --delete-conflicting-outputs
flutter build ios --no-codesign   # iOS release build, as CI checks it
```

Integration tests live in `integration_test/` and run in CI on an Android emulator and an iOS simulator on every relevant change — see [docs/integration-testing.md](docs/integration-testing.md) for local commands.

### Localization Workflow

Runtime localization uses Flutter's native `gen_l10n` pipeline with ARB files in `lib/l10n/`.

- Source strings live in `lib/l10n/app_en.arb`
- Translated strings live directly in `lib/l10n/app_es.arb`, `lib/l10n/app_id.arb`, `lib/l10n/app_ja.arb`, `lib/l10n/app_ru.arb`, and `lib/l10n/app_zh_Hans.arb`
- Generated localizations are produced with `flutter gen-l10n`
- Target locales are currently `es`, `id`, `ja`, `ru`, and Simplified Chinese (`zh_Hans`)
- Flutter also keeps a matching `app_zh.arb` base fallback because script-code locales require a base `zh` ARB
- Update translations directly in the ARB files, either manually or with the coding agent
- Regenerate Flutter localization output with `flutter gen-l10n`
- Check for untranslated messages in `build/untranslated_messages.json`
- Run `flutter analyze` and `flutter test`
- If a translation is wrong or awkward, contributors should open an issue or send a pull request against the ARB files

See [docs/translation-workflow.md](docs/translation-workflow.md) for the repo-specific translation workflow.

### Optional Firebase Functions Workflow

```bash
cd functions
npm ci
npm run build
```

To deploy the backend and Firestore rules:

```bash
firebase deploy --only functions,firestore:rules
```

## Project Structure

```text
lib/
|-- app.dart
|-- main.dart
|-- firebase_options.dart
|-- config/
|-- core/
|-- l10n/
|-- features/
|   |-- ankidroid/
|   |-- backup/
|   |-- dictionary/
|   |-- free_books/
|   |-- library/
|   |-- manga/
|   |-- reader/
|   |-- settings/
|   |-- stats/
|   |-- sync/
|   |-- vocabulary/
|   |-- wanikani/
|   |-- word_audio/
|   `-- you/
`-- shared/

packages/    # local_manga_ocr (on-device OCR), rar_reader (CBR files), vendored mecab_for_dart
ios/         # iOS app; native code is in Runner/AppDelegate.swift
functions/   # Optional TypeScript Firebase Functions
docs/        # Documentation site content and landing page
site/        # MkDocs build for the documentation site
tools/       # OCR model manifest, benchmarks, free-book catalogs, store image tooling
```

Feature modules follow a `data/` and `presentation/` split for models, repositories, services, providers, screens, and widgets.

## Contributing

Contributions are welcome. Before opening a pull request:

1. Fork the repository.
2. Create a branch for your change.
3. Run `flutter analyze` and `flutter test`.
4. Include any required code generation updates, including `flutter gen-l10n` when localization files change.

See [CLAUDE.md](CLAUDE.md) for additional codebase conventions and architecture notes.

## License

This project is licensed under the GNU Affero General Public License v3.0. See [LICENSE](LICENSE) for details.
