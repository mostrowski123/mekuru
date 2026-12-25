import 'dart:convert';

import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/backup/data/models/backup_manifest.dart';
import 'package:mekuru/features/backup/data/repositories/pending_book_data_repository.dart';
import 'package:mekuru/features/backup/data/services/backup_scheduler.dart';
import 'package:mekuru/features/backup/data/services/backup_serializer.dart';
import 'package:mekuru/features/backup/data/services/book_match_service.dart';
import 'package:mekuru/features/dictionary/data/repositories/dictionary_repository.dart';
import 'package:mekuru/features/manga/data/services/manga_lookup_override_storage.dart';
import 'package:mekuru/features/reader/data/services/reader_settings_storage.dart';
import 'package:mekuru/features/settings/data/services/app_settings_storage.dart';
import 'package:mekuru/features/wanikani/data/services/wanikani_storage.dart';
import 'package:mekuru/features/stats/data/repositories/stats_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Reads the current app state (DB + SharedPreferences) and produces
/// a [BackupManifest] ready for serialization.
class BackupService {
  final AppDatabase _db;
  final BookMatchService _bookMatchService;

  BackupService(this._db, this._bookMatchService);

  /// All app-level SharedPreferences keys to include in backup, derived from
  /// the storage classes that own them so new settings are picked up
  /// automatically.
  static const List<String> appKeys = [
    ...SharedPreferencesAppSettingsStorage.allKeys,
    MangaLookupOverrideStorage.prefsKey,
    BackupScheduler.intervalKey,
    WanikaniStorage.snapshotPrefsKey,
  ];

  /// All reader.* SharedPreferences keys to include in backup.
  static const List<String> readerKeys =
      SharedPreferencesReaderSettingsStorage.allKeys;

  /// Every backed-up SharedPreferences value, typed as stored.
  Future<BackupSettings> collectSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return BackupSettings(
      app: _readPrefsMap(prefs, appKeys),
      reader: _readPrefsMap(prefs, readerKeys),
    );
  }

  /// A manifest carrying only settings. The full backup ships the database
  /// itself, so this sidecar must not duplicate rows or hash every book.
  Future<BackupManifest> createSettingsOnlyManifest() async {
    return BackupManifest(
      version: BackupManifest.currentVersion,
      createdAt: DateTime.now().toUtc(),
      settings: await collectSettings(),
      savedWords: const [],
      books: const [],
    );
  }

  Future<BackupManifest> createBackup() async {
    final settings = await collectSettings();
    // Filed under this device's book ids: each goes with its book instead.
    // Only those an older backup left for a book not imported yet stay.
    final corrections = MangaLookupOverrideStorage.byBook(
      settings.app.remove(MangaLookupOverrideStorage.prefsKey),
    );
    final dictionaries = DictionaryRepository(_db);
    final dictionaryPreferences = await dictionaries.getAllDictionaries();

    final userDefinitions = await dictionaries.getUserDefinitions();
    final savedWords = await _db.select(_db.savedWords).get();
    final books = await _db.select(_db.books).get();
    final serverConnections = await _db.select(_db.serverConnections).get();

    final allCollections = await _db.select(_db.collections).get();
    final memberships = await _db.select(_db.bookCollections).get();
    final collectionNameById = {for (final c in allCollections) c.id: c.name};
    final collectionRefsByBook = <int, List<BackupCollectionRef>>{};
    for (final m in memberships) {
      final name = collectionNameById[m.collectionId];
      if (name != null) {
        collectionRefsByBook
            .putIfAbsent(m.bookId, () => [])
            .add(BackupCollectionRef(name: name, position: m.position));
      }
    }

    final statsRepository = StatsRepository(_db);
    final readingSessions = await statsRepository.getAllSessions();
    final wordEvents = await statsRepository.getAllWordEvents();

    final bookEntries = <BackupBookEntry>[];
    for (final book in books) {
      final bookKey = await _bookMatchService.generatePreferredKey(
        book.title,
        book.bookType,
        book.filePath,
      );

      final bookmarks = await (_db.select(
        _db.bookmarks,
      )..where((t) => t.bookId.equals(book.id))).get();

      final highlights = await (_db.select(
        _db.highlights,
      )..where((t) => t.bookId.equals(book.id))).get();

      bookEntries.add(
        BackupBookEntry(
          bookKey: bookKey,
          title: book.title,
          bookType: book.bookType,
          language: book.language,
          pageProgressionDirection: book.pageProgressionDirection,
          primaryWritingMode: book.primaryWritingMode,
          lastReadCfi: book.lastReadCfi,
          readProgress: book.readProgress,
          lastReadAt: book.lastReadAt,
          overrideVerticalText: book.overrideVerticalText,
          overrideReadingDirection: book.overrideReadingDirection,
          mangaSpreadShift: book.mangaSpreadShift,
          mangaViewMode: book.mangaViewMode,
          favorite: book.isFavorite,
          collections: collectionRefsByBook[book.id] ?? const [],
          sourceFingerprint: book.sourceFingerprint,
          lookupCorrections: corrections[book.id] ?? const {},
          serverLink: book.serverConnectionId != null && book.remoteIds != null
              ? BackupServerLink(
                  connectionId: book.serverConnectionId!,
                  remoteIds: book.remoteIds!,
                )
              : null,
          bookmarks: bookmarks
              .map(
                (bm) => BackupBookmarkEntry(
                  cfi: bm.cfi,
                  progress: bm.progress,
                  chapterTitle: bm.chapterTitle,
                  userNote: bm.userNote,
                  dateAdded: bm.dateAdded,
                ),
              )
              .toList(),
          highlights: highlights
              .map(
                (hl) => BackupHighlightEntry(
                  cfiRange: hl.cfiRange,
                  selectedText: hl.selectedText,
                  color: hl.color,
                  userNote: hl.userNote,
                  dateAdded: hl.dateAdded,
                ),
              )
              .toList(),
        ),
      );
    }

    // Restored data whose book has not been imported again yet: this may be
    // the only copy left.
    for (final row in await PendingBookDataRepository(_db).getAll()) {
      if (BackupSerializer.tryDecodeBookEntry(row) case final entry?) {
        bookEntries.add(entry);
      }
    }

    for (final book in books) {
      corrections.remove(book.id);
    }
    if (corrections.isNotEmpty) {
      settings.app[MangaLookupOverrideStorage.prefsKey] = jsonEncode({
        for (final MapEntry(:key, :value) in corrections.entries) '$key': value,
      });
    }

    return BackupManifest(
      version: BackupManifest.currentVersion,
      createdAt: DateTime.now().toUtc(),
      settings: settings,
      dictionaryPreferences: dictionaryPreferences
          .map(
            (dictionary) => BackupDictionaryPreference(
              name: dictionary.name,
              sortOrder: dictionary.sortOrder,
              isEnabled: dictionary.isEnabled,
            ),
          )
          .toList(growable: false),
      userDefinitions: [
        for (final entry in userDefinitions)
          BackupUserDefinition(
            term: entry.expression,
            reading: entry.reading,
            definition: DictionaryRepository.userDefinitionText(entry),
          ),
      ],
      savedWords: savedWords
          .map(
            (w) => BackupSavedWordEntry(
              expression: w.expression,
              reading: w.reading,
              glossaries: w.glossaries,
              sentenceContext: w.sentenceContext,
              dateAdded: w.dateAdded,
            ),
          )
          .toList(),
      books: bookEntries,
      collections: allCollections.map((c) => c.name).toList(),
      favoriteCollections: [
        for (final c in allCollections)
          if (c.isFavorite) c.name,
      ],
      serverConnections: serverConnections
          .map(
            (c) => BackupServerConnection(
              id: c.id,
              serverType: c.serverType,
              name: c.name,
              baseUrl: c.baseUrl,
              allowSelfSignedCert: c.allowSelfSignedCert,
            ),
          )
          .toList(),
      readingSessions: readingSessions
          .map(
            (s) => BackupReadingSessionEntry(
              bookId: s.bookId,
              bookFormat: s.bookFormat,
              startedAt: s.startedAt,
              durationMs: s.durationMs,
              pagesTurned: s.pagesTurned,
              charactersRead: s.charactersRead,
              lookups: s.lookups,
              wordsSaved: s.wordsSaved,
            ),
          )
          .toList(),
      wordEvents: wordEvents
          .map(
            (e) => BackupWordEventEntry(
              kind: e.kind,
              expression: e.expression,
              source: e.source,
              createdAt: e.createdAt,
            ),
          )
          .toList(),
    );
  }

  Map<String, dynamic> _readPrefsMap(
    SharedPreferences prefs,
    List<String> keys,
  ) {
    final map = <String, dynamic>{};
    for (final key in keys) {
      final value = prefs.get(key);
      if (value != null) {
        map[key] = value;
      }
    }
    return map;
  }
}
