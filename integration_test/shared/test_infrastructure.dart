import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart'
    show TestWidgetsFlutterBinding, addTearDown;
import 'package:mekuru/app.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:path/path.dart' as p;
import 'package:mekuru/features/backup/presentation/providers/backup_providers.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/data/services/reader_settings_storage.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/screens/reader_screen.dart';
import 'package:mekuru/features/settings/data/services/app_settings_storage.dart';
import 'package:mekuru/features/settings/presentation/providers/app_settings_providers.dart';
import 'package:mekuru/main.dart' show databaseProvider;

import '../../test/test_app.dart';

// ──────────────── In-Memory Storage ────────────────

/// In-memory implementation of [AppSettingsStorage] for integration tests.
/// Avoids SharedPreferences dependency while still testing provider wiring.
class InMemoryAppSettingsStorage implements AppSettingsStorage {
  AppLanguage? _appLanguage;
  ThemeMode? _themeMode;
  String? _sortOrder;
  int? _libraryColumns;
  double? _lookupFontSize;
  List<String> _searchHistory = const [];
  bool? _filterRomanLetters;
  String? _ankidroidConfig;
  String? _startupScreen;
  bool? _autoFocusSearch;
  String? _colorTheme;
  bool? _pureBlack;
  int? _autoCropWhiteThreshold;
  String? _ocrServerUrl;
  bool? _ocrServerAllowSelfSigned;

  @override
  Future<AppLanguage?> loadAppLanguage() async => _appLanguage;
  @override
  Future<void> saveAppLanguage(AppLanguage language) async =>
      _appLanguage = language;

  @override
  Future<ThemeMode?> loadThemeMode() async => _themeMode;
  @override
  Future<void> saveThemeMode(ThemeMode mode) async => _themeMode = mode;

  @override
  Future<String?> loadSortOrder() async => _sortOrder;
  @override
  Future<void> saveSortOrder(String order) async => _sortOrder = order;

  @override
  Future<int?> loadLibraryColumns() async => _libraryColumns;
  @override
  Future<void> saveLibraryColumns(int columns) async =>
      _libraryColumns = columns;

  @override
  Future<double?> loadLookupFontSize() async => _lookupFontSize;
  @override
  Future<void> saveLookupFontSize(double size) async => _lookupFontSize = size;

  @override
  Future<List<String>> loadSearchHistory() async => _searchHistory;
  @override
  Future<void> saveSearchHistory(List<String> history) async =>
      _searchHistory = List<String>.of(history);

  @override
  Future<bool?> loadFilterRomanLetters() async => _filterRomanLetters;
  @override
  Future<void> saveFilterRomanLetters(bool value) async =>
      _filterRomanLetters = value;

  @override
  Future<String?> loadAnkidroidConfig() async => _ankidroidConfig;
  @override
  Future<void> saveAnkidroidConfig(String configJson) async =>
      _ankidroidConfig = configJson;

  @override
  Future<String?> loadStartupScreen() async => _startupScreen;
  @override
  Future<void> saveStartupScreen(String screen) async =>
      _startupScreen = screen;

  String? _homeTabs;
  @override
  Future<String?> loadHomeTabs() async => _homeTabs;
  @override
  Future<void> saveHomeTabs(String layoutJson) async => _homeTabs = layoutJson;

  String? _sentenceTranslationMode;
  @override
  Future<String?> loadSentenceTranslationMode() async =>
      _sentenceTranslationMode;
  @override
  Future<void> saveSentenceTranslationMode(String mode) async =>
      _sentenceTranslationMode = mode;

  String? _translationModel;
  @override
  Future<String?> loadTranslationModel() async => _translationModel;
  @override
  Future<void> saveTranslationModel(String model) async =>
      _translationModel = model;

  @override
  Future<bool?> loadAutoFocusSearch() async => _autoFocusSearch;
  @override
  Future<void> saveAutoFocusSearch(bool value) async =>
      _autoFocusSearch = value;

  bool? _lowRamMode;
  @override
  Future<bool?> loadLowRamMode() async => _lowRamMode;
  @override
  Future<void> saveLowRamMode(bool value) async => _lowRamMode = value;

  bool? _lowRamHintNever;
  @override
  Future<bool?> loadLowRamHintNever() async => _lowRamHintNever;
  @override
  Future<void> saveLowRamHintNever(bool value) async =>
      _lowRamHintNever = value;

  DateTime? _lowRamHintLastShown;
  @override
  Future<DateTime?> loadLowRamHintLastShown() async => _lowRamHintLastShown;
  @override
  Future<void> saveLowRamHintLastShown(DateTime value) async =>
      _lowRamHintLastShown = value;

  @override
  Future<String?> loadColorTheme() async => _colorTheme;
  @override
  Future<void> saveColorTheme(String theme) async => _colorTheme = theme;

  @override
  Future<bool?> loadPureBlack() async => _pureBlack;
  @override
  Future<void> savePureBlack(bool value) async => _pureBlack = value;

  @override
  Future<int?> loadAutoCropWhiteThreshold() async => _autoCropWhiteThreshold;
  @override
  Future<void> saveAutoCropWhiteThreshold(int value) async =>
      _autoCropWhiteThreshold = value;

  @override
  Future<String?> loadOcrServerUrl() async => _ocrServerUrl;
  @override
  Future<void> saveOcrServerUrl(String url) async => _ocrServerUrl = url;

  @override
  Future<bool?> loadOcrServerAllowSelfSigned() async =>
      _ocrServerAllowSelfSigned;
  @override
  Future<void> saveOcrServerAllowSelfSigned(bool value) async =>
      _ocrServerAllowSelfSigned = value;

  bool? _enhancedFuriganaDictEnabled;
  @override
  Future<bool?> loadEnhancedFuriganaDictEnabled() async =>
      _enhancedFuriganaDictEnabled;
  @override
  Future<void> saveEnhancedFuriganaDictEnabled(bool enabled) async =>
      _enhancedFuriganaDictEnabled = enabled;
}

/// In-memory implementation of [ReaderSettingsStorage] for integration tests.
class InMemoryReaderSettingsStorage implements ReaderSettingsStorage {
  ReaderSettings? _settings;

  @override
  Future<ReaderSettings?> load() async => _settings;

  @override
  Future<void> save(ReaderSettings settings) async => _settings = settings;
}

// ──────────────── Database Seeding ────────────────

/// Creates an in-memory Drift database for integration tests.
AppDatabase createTestDatabase() => AppDatabase(NativeDatabase.memory());

/// Seeds the database with 2 dictionaries and sample entries.
Future<void> seedDictionaries(AppDatabase db) async {
  // Insert dictionary metas.
  await db
      .into(db.dictionaryMetas)
      .insert(
        DictionaryMetasCompanion.insert(
          name: 'JMdict',
          sortOrder: const Value(0),
        ),
      );
  await db
      .into(db.dictionaryMetas)
      .insert(
        DictionaryMetasCompanion.insert(
          name: 'Example Dictionary',
          sortOrder: const Value(1),
        ),
      );

  // Sample Japanese words with glossaries.
  final words = <(String expression, String reading, List<String> glossaries)>[
    ('食べる', 'たべる', ['to eat', 'to take (a meal)']),
    ('飲む', 'のむ', ['to drink', 'to swallow']),
    ('走る', 'はしる', ['to run', 'to dash']),
    ('読む', 'よむ', ['to read', 'to recite']),
    ('書く', 'かく', ['to write', 'to compose']),
    ('見る', 'みる', ['to see', 'to look at', 'to watch']),
    ('聞く', 'きく', ['to hear', 'to listen', 'to ask']),
    ('話す', 'はなす', ['to speak', 'to talk', 'to tell']),
    ('行く', 'いく', ['to go', 'to move (in a direction)']),
    ('来る', 'くる', ['to come', 'to arrive']),
    ('食べ物', 'たべもの', ['food', 'provisions']),
    ('飲み物', 'のみもの', ['drink', 'beverage']),
    ('大きい', 'おおきい', ['big', 'large', 'great']),
    ('小さい', 'ちいさい', ['small', 'little', 'tiny']),
    ('新しい', 'あたらしい', ['new', 'novel', 'recent']),
    ('古い', 'ふるい', ['old', 'aged', 'ancient']),
    ('日本語', 'にほんご', ['Japanese (language)']),
    ('英語', 'えいご', ['English (language)']),
    ('学校', 'がっこう', ['school']),
    ('先生', 'せんせい', ['teacher', 'master', 'doctor']),
  ];

  for (final (expression, reading, glossaries) in words) {
    // Insert into JMdict (id=1).
    await db
        .into(db.dictionaryEntries)
        .insert(
          DictionaryEntriesCompanion.insert(
            expression: expression,
            reading: Value(reading),
            glossaries: jsonEncode(glossaries),
            dictionaryId: 1,
            definitionTags: const Value('v1'),
            termTags: const Value('P'),
          ),
        );
    // Insert into Example Dictionary (id=2) with alternate glossary.
    await db
        .into(db.dictionaryEntries)
        .insert(
          DictionaryEntriesCompanion.insert(
            expression: expression,
            reading: Value(reading),
            glossaries: jsonEncode(['${glossaries.first} (alt)']),
            dictionaryId: 2,
          ),
        );
  }
}

/// Seeds the database with vocabulary (saved words).
Future<void> seedVocabulary(AppDatabase db, {int count = 5}) async {
  final words =
      <
        (
          String expression,
          String reading,
          List<String> glossaries,
          String context,
        )
      >[
        ('食べる', 'たべる', ['to eat'], '毎日ご飯を食べる。'),
        ('飲む', 'のむ', ['to drink'], '水を飲む。'),
        ('走る', 'はしる', ['to run'], '公園で走る。'),
        ('食べ物', 'たべもの', ['food'], '美味しい食べ物が好きです。'),
        ('大きい', 'おおきい', ['big', 'large'], 'あの建物は大きい。'),
        ('読む', 'よむ', ['to read'], '本を読む。'),
        ('書く', 'かく', ['to write'], '手紙を書く。'),
        ('見る', 'みる', ['to see', 'to watch'], '映画を見る。'),
      ];

  for (var i = 0; i < count && i < words.length; i++) {
    final (expression, reading, glossaries, context) = words[i];
    await db
        .into(db.savedWords)
        .insert(
          SavedWordsCompanion.insert(
            expression: expression,
            reading: Value(reading),
            glossaries: jsonEncode(glossaries),
            sentenceContext: Value(context),
          ),
        );
  }
}

/// Seeds the database with book metadata (no actual files needed).
Future<void> seedBooks(AppDatabase db, {int count = 3}) async {
  final books = <(String title, String filePath)>[
    ('吾輩は猫である', '/fake/path/wagahai.epub'),
    ('走れメロス', '/fake/path/melos.epub'),
    ('羅生門', '/fake/path/rashomon.epub'),
    ('坊っちゃん', '/fake/path/botchan.epub'),
    ('こころ', '/fake/path/kokoro.epub'),
  ];

  for (var i = 0; i < count && i < books.length; i++) {
    final (title, filePath) = books[i];
    await db
        .into(db.books)
        .insert(BooksCompanion.insert(title: title, filePath: filePath));
  }
}

// ──────────────── App Builder ────────────────

/// Unmounts the app when the test ends, before the test closes its database.
/// flutter_test unmounts only after a test that passed. A failed one left the
/// screen mounted with its database streams open, and the test's
/// `db.close()` never completed: the run hung, reported as "(tearDownAll) -
/// did not complete", until a watchdog stopped it. Tear-downs run newest
/// first, so this one, added as the app is built, runs before a `db.close()`
/// added when the database was made.
void _unmountAtTearDown() {
  addTearDown(() async {
    runApp(const SizedBox.shrink());
    await TestWidgetsFlutterBinding.instance.pump();
  });
}

/// How long the reader gives a book to show in these tests, where the app
/// itself gives 15 seconds. A CI simulator's WebView took 4 to 10 seconds
/// just to start, and once more than 15 (reader_bad_href_test, 2026-12-05):
/// the reader said the book took too long before its page had run a line.
const readerLoadTimeoutInTests = Duration(seconds: 60);

/// How long a test waits for the reader's loading overlay to go when it
/// opens a book: [readerLoadTimeoutInTests], and time to notice.
const readerOpenWait = Duration(seconds: 70);

/// Builds a test app with standard provider overrides for integration tests.
///
/// The [home] widget is wrapped in a localized MaterialApp with ProviderScope.
/// Pass [appSettingsStorage] / [readerSettingsStorage] to inspect or reuse a
/// specific storage instance across rebuilds (useful for persistence tests),
/// and the app's global `navigatorKey` for code that shows dialogs through
/// it.
Widget buildIntegrationTestApp({
  required AppDatabase db,
  required Widget home,
  InMemoryAppSettingsStorage? appSettingsStorage,
  InMemoryReaderSettingsStorage? readerSettingsStorage,
  List<Override> extraOverrides = const [],
  GlobalKey<NavigatorState>? navigatorKey,
}) {
  _unmountAtTearDown();
  ReaderScreen.debugLoadTimeout = readerLoadTimeoutInTests;
  return ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      appSettingsStorageProvider.overrideWithValue(
        appSettingsStorage ?? InMemoryAppSettingsStorage(),
      ),
      readerSettingsStorageProvider.overrideWithValue(
        readerSettingsStorage ?? InMemoryReaderSettingsStorage(),
      ),
      proUnlockedProvider.overrideWithBuild((ref, notifier) => false),
      autoBackupCheckerProvider.overrideWith((ref) async {}),
      ...extraOverrides,
    ],
    child: buildLocalizedTestApp(home: home, navigatorKey: navigatorKey),
  );
}

/// Like [buildIntegrationTestApp], but boots the real [MekuruApp] root —
/// including its startup post-frame hooks — instead of wrapping a single
/// screen. MekuruApp is its own MaterialApp, so it must not be nested in
/// [buildLocalizedTestApp].
Widget buildIntegrationTestRealApp({
  required AppDatabase db,
  List<Override> extraOverrides = const [],
}) {
  _unmountAtTearDown();
  ReaderScreen.debugLoadTimeout = readerLoadTimeoutInTests;
  return ProviderScope(
    overrides: [
      databaseProvider.overrideWithValue(db),
      appSettingsStorageProvider.overrideWithValue(
        InMemoryAppSettingsStorage(),
      ),
      readerSettingsStorageProvider.overrideWithValue(
        InMemoryReaderSettingsStorage(),
      ),
      proUnlockedProvider.overrideWithBuild((ref, notifier) => false),
      autoBackupCheckerProvider.overrideWith((ref) async {}),
      ...extraOverrides,
    ],
    child: const MekuruApp(),
  );
}

// ──────────────── Fixture EPUB ────────────────

/// Writes a minimal single-chapter Japanese EPUB into [dir] and returns
/// its path. Shared by every flow test that needs a real import.
Future<String> writeFixtureEpub(
  Directory dir, {
  required String title,
  String body = '<p>テスト。</p>',
}) async {
  final archive = Archive();

  final containerXml =
      '<?xml version="1.0" encoding="UTF-8"?>'
      '<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">'
      '<rootfiles>'
      '<rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml"/>'
      '</rootfiles>'
      '</container>';
  final containerBytes = utf8.encode(containerXml);
  archive.addFile(
    ArchiveFile(
      'META-INF/container.xml',
      containerBytes.length,
      containerBytes,
    ),
  );

  final opfXml =
      '<?xml version="1.0" encoding="UTF-8"?>'
      '<package xmlns="http://www.idpf.org/2007/opf" version="3.0">'
      '<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">'
      '<dc:title>$title</dc:title>'
      '<dc:language>ja</dc:language>'
      '</metadata>'
      '<manifest>'
      '<item id="chapter1" href="chapter1.xhtml" media-type="application/xhtml+xml"/>'
      '</manifest>'
      '<spine><itemref idref="chapter1"/></spine>'
      '</package>';
  final opfBytes = utf8.encode(opfXml);
  archive.addFile(ArchiveFile('OEBPS/content.opf', opfBytes.length, opfBytes));

  final chapterBytes = utf8.encode(
    '<?xml version="1.0" encoding="UTF-8"?>'
    '<html xmlns="http://www.w3.org/1999/xhtml">'
    '<head><title>Chapter 1</title></head>'
    '<body>$body</body>'
    '</html>',
  );
  archive.addFile(
    ArchiveFile('OEBPS/chapter1.xhtml', chapterBytes.length, chapterBytes),
  );

  final epubPath = p.join(dir.path, 'fixture.epub');
  await File(epubPath).writeAsBytes(ZipEncoder().encode(archive));
  return epubPath;
}
