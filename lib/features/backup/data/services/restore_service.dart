import 'package:drift/drift.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/backup/data/models/backup_manifest.dart';
import 'package:mekuru/features/backup/data/models/pending_dictionary_restore.dart';
import 'package:mekuru/features/backup/data/repositories/pending_book_data_repository.dart';
import 'package:mekuru/features/backup/data/services/backup_serializer.dart';
import 'package:mekuru/features/backup/data/services/book_match_service.dart';
import 'package:mekuru/features/manga/data/services/manga_lookup_override_storage.dart';
import 'package:mekuru/features/settings/data/services/app_settings_storage.dart';
import 'package:mekuru/features/sync/data/repositories/server_connection_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Result of a full restore operation.
class RestoreResult {
  final bool settingsRestored;
  final RestoreDictionaryPreferencesResult dictionaryPreferencesResult;
  final RestoreWordResult wordsResult;
  final RestoreBookResult booksResult;
  final List<String> errors;

  const RestoreResult({
    required this.settingsRestored,
    this.dictionaryPreferencesResult =
        const RestoreDictionaryPreferencesResult(),
    required this.wordsResult,
    required this.booksResult,
    this.errors = const [],
  });
}

/// Result of restoring saved words.
class RestoreWordResult {
  final int added;
  final int skipped;

  const RestoreWordResult({required this.added, required this.skipped});
}

/// Result of restoring book data.
class RestoreBookResult {
  final int applied;
  final int pending;
  final List<BookRestoreConflict> conflicts;

  const RestoreBookResult({
    required this.applied,
    required this.pending,
    required this.conflicts,
  });
}

/// A book that exists in both backup and library with existing user data.
class BookRestoreConflict {
  final BackupBookEntry backupEntry;
  final Book existingBook;

  const BookRestoreConflict({
    required this.backupEntry,
    required this.existingBook,
  });

  /// Whether the backup is where the book was read last. Without both dates,
  /// the one that got further counts.
  bool get backupIsNewer {
    final backup = backupEntry.lastReadAt;
    final here = existingBook.lastReadAt;
    return backup != null && here != null
        ? backup.isAfter(here)
        : backupEntry.readProgress > existingBook.readProgress;
  }
}

/// Orchestrates restoring from a [BackupManifest].
class RestoreService {
  final AppDatabase _db;
  final BookMatchService _bookMatchService;
  final PendingBookDataRepository _pendingRepo;
  final _lookupCorrections = MangaLookupOverrideStorage();

  RestoreService(this._db, this._bookMatchService, this._pendingRepo);

  /// Restore all settings from backup.
  Future<bool> restoreSettings(BackupManifest manifest) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await applySettings(
        prefs,
        BackupSettings(
          // Belongs to books, which [restoreBooks] knows.
          app: {...manifest.settings.app}
            ..remove(MangaLookupOverrideStorage.prefsKey),
          reader: manifest.settings.reader,
        ),
      );
      _syncPreloadedThemeSettings(manifest.settings.app);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Writes every backed-up preference into [prefs] with its original type.
  ///
  /// Static and database-free on purpose: the boot-time full restore applies
  /// settings before any [AppDatabase] exists.
  static Future<void> applySettings(
    SharedPreferences prefs,
    BackupSettings settings,
  ) async {
    for (final entry in settings.app.entries) {
      await _writePrefsValue(prefs, entry.key, entry.value);
    }
    for (final entry in settings.reader.entries) {
      await _writePrefsValue(prefs, entry.key, entry.value);
    }
  }

  /// Restore saved words, merging by expression+reading: a word already on
  /// this device is skipped. One saved twice, with a sentence each, comes back
  /// twice.
  Future<RestoreWordResult> restoreSavedWords(BackupManifest manifest) async {
    int added = 0;
    int skipped = 0;
    if (manifest.savedWords.isEmpty) {
      return const RestoreWordResult(added: 0, skipped: 0);
    }
    final words = _db.savedWords;
    final here = {
      for (final row in await (_db.selectOnly(
        words,
      )..addColumns([words.expression, words.reading])).get())
        (row.read(words.expression), row.read(words.reading)),
    };

    for (final word in manifest.savedWords) {
      if (here.contains((word.expression, word.reading))) {
        skipped++;
        continue;
      }

      await _db
          .into(_db.savedWords)
          .insert(
            SavedWordsCompanion.insert(
              expression: word.expression,
              reading: Value(word.reading),
              glossaries: word.glossaries,
              sentenceContext: Value(word.sentenceContext),
              dateAdded: Value(word.dateAdded),
            ),
          );
      added++;
    }

    return RestoreWordResult(added: added, skipped: skipped);
  }

  /// Restore reading statistics.
  ///
  /// Reading sessions are filled only when the table is still empty locally:
  /// interleaving two devices' session histories was judged riskier than
  /// preserving whichever history the device already has, and no migration
  /// ever backfills sessions, so the empty check is a faithful "this device
  /// has no history yet" signal. Word events don't get that luxury — the v19
  /// upgrade backfills them from saved_words, so the table is almost never
  /// empty on an upgraded install — and they carry a usable identity
  /// (kind + expression + source + createdAt), so they are merged instead:
  /// backup events not already present locally are inserted. Both paths keep
  /// a repeated restore a no-op. `bookId` is written verbatim: it is display
  /// metadata and is never joined against Books.
  Future<void> restoreStats(BackupManifest manifest) async {
    await _fillIfEmpty(
      _db.readingSessions,
      manifest.readingSessions
          .map(
            (s) => ReadingSessionsCompanion.insert(
              bookId: Value(s.bookId),
              bookFormat: s.bookFormat,
              startedAt: s.startedAt,
              durationMs: s.durationMs,
              pagesTurned: Value(s.pagesTurned),
              charactersRead: Value(s.charactersRead),
              lookups: Value(s.lookups),
              wordsSaved: Value(s.wordsSaved),
            ),
          )
          .toList(),
    );

    await _mergeWordEvents(manifest.wordEvents);
  }

  /// Inserts the backup's word events that are not already present locally.
  ///
  /// Identity is (kind, expression, source, createdAt), compared on the epoch
  /// instant — local rows come back from Drift in local time while backup
  /// entries parse as UTC, and DateTime's == is zone-sensitive. Duplicate
  /// counting is harmless to the charts (they dedupe by expression), but
  /// skipping exact duplicates keeps repeated restores from growing the
  /// table.
  Future<void> _mergeWordEvents(List<BackupWordEventEntry> events) async {
    if (events.isEmpty) return;

    // One key builder for both row types keeps the two sides congruent.
    (String, String, String, int) key(
      String kind,
      String expression,
      String source,
      DateTime createdAt,
    ) => (kind, expression, source, createdAt.millisecondsSinceEpoch);

    final seen = {
      for (final e in await _db.select(_db.wordEvents).get())
        key(e.kind, e.expression, e.source, e.createdAt),
    };
    final toInsert = [
      for (final e in events)
        if (seen.add(key(e.kind, e.expression, e.source, e.createdAt)))
          WordEventsCompanion.insert(
            kind: e.kind,
            expression: e.expression,
            source: Value(e.source),
            // Explicit: the column defaults to now(), which would
            // rewrite every restored event to the restore time.
            createdAt: Value(e.createdAt),
          ),
    ];
    if (toInsert.isEmpty) return;
    await _db.batch((batch) => batch.insertAll(_db.wordEvents, toInsert));
  }

  /// Batch-inserts [rows] into [table], but only when the table is still
  /// untouched.
  ///
  /// Reading sessions are restored all-or-nothing: a device that has already
  /// recorded sessions of its own keeps them, rather than ending up with a
  /// backup's history interleaved into it.
  Future<void> _fillIfEmpty<T extends Table, D>(
    TableInfo<T, D> table,
    List<Insertable<D>> rows,
  ) async {
    if (rows.isEmpty) return;
    final existing = await (_db.select(table)..limit(1)).get();
    if (existing.isNotEmpty) return;
    await _db.batch((batch) => batch.insertAll(table, rows));
  }

  /// Restore book data. Returns conflicts for the UI to resolve.
  Future<RestoreBookResult> restoreBooks(BackupManifest manifest) async {
    // Recreate every collection up front so empty ones survive too;
    // memberships are applied per book in [applyBookData].
    for (final name in manifest.collections) {
      await _ensureCollection(name);
    }
    // Only ever sets the flag: a backup from before favorites lists none
    // and must not clear the ones the user has now.
    if (manifest.favoriteCollections.isNotEmpty) {
      await (_db.update(_db.collections)
            ..where((t) => t.name.isIn(manifest.favoriteCollections)))
          .write(const CollectionsCompanion(isFavorite: Value(true)));
    }

    // Recreate server connections and remap each book's link to this
    // device's connection ids, so links survive the pending-data path too.
    final connectionIdMap = await _restoreServerConnections(manifest);
    final books = [
      for (final entry in manifest.books)
        entry.serverLink == null
            ? entry
            : entry.copyWithServerLink(
                connectionIdMap.containsKey(entry.serverLink!.connectionId)
                    ? BackupServerLink(
                        connectionId:
                            connectionIdMap[entry.serverLink!.connectionId]!,
                        remoteIds: entry.serverLink!.remoteIds,
                      )
                    : null,
              ),
    ];

    final existingBooks = await _db.select(_db.books).get();
    final matches = await _bookMatchService.matchAll(books, existingBooks);

    await _restoreOldLookupCorrections(manifest);

    final conflicts = <BookRestoreConflict>[];
    final waiting = <String, List<String>>{};
    int applied = 0;
    int pending = 0;

    for (final (i, entry) in books.indexed) {
      final match = matches[i];
      if (match != null) {
        final hasData = await _bookHasUserData(match);
        if (hasData) {
          conflicts.add(
            BookRestoreConflict(backupEntry: entry, existingBook: match),
          );
        } else {
          await applyBookData(match.id, entry);
          applied++;
          // Clears what an earlier restore may have left waiting for it.
          waiting.putIfAbsent(entry.bookKey, () => []);
        }
      } else {
        waiting
            .putIfAbsent(entry.bookKey, () => [])
            .add(BackupSerializer.encodeBookEntry(entry));
        pending++;
      }
    }
    for (final MapEntry(:key, :value) in waiting.entries) {
      await _pendingRepo.replace(key, value);
    }

    return RestoreBookResult(
      applied: applied,
      pending: pending,
      conflicts: conflicts,
    );
  }

  /// The lookup corrections a backup up to 1.83.1 files under the book ids of
  /// the device it was made on. Here an id may be another book's, or none's
  /// yet, and nothing in the file tells: they are added there as they always
  /// were, but never in place of one made here.
  Future<void> _restoreOldLookupCorrections(BackupManifest manifest) async {
    final corrections = MangaLookupOverrideStorage.byBook(
      manifest.settings.app[MangaLookupOverrideStorage.prefsKey],
    );
    for (final MapEntry(key: id, :value) in corrections.entries) {
      await _lookupCorrections.merge(id, value, replace: false);
    }
  }

  /// Recreate the backup's server connections on this device and return the
  /// backup-id → local-id map. A connection matching an existing one (same
  /// type + base URL, case-insensitive) is reused as-is; new ones are
  /// created **disabled** — credentials never travel in backups and must be
  /// re-entered before sync resumes.
  Future<Map<int, int>> _restoreServerConnections(
    BackupManifest manifest,
  ) async {
    if (manifest.serverConnections.isEmpty) return const {};
    final existing = await _db.select(_db.serverConnections).get();
    final map = <int, int>{};
    for (final backup in manifest.serverConnections) {
      final match = existing
          .where(
            (c) =>
                c.serverType == backup.serverType &&
                c.baseUrl.toLowerCase() == backup.baseUrl.toLowerCase(),
          )
          .firstOrNull;
      if (match != null) {
        map[backup.id] = match.id;
        continue;
      }
      map[backup.id] = await _db
          .into(_db.serverConnections)
          .insert(
            ServerConnectionsCompanion.insert(
              serverType: backup.serverType,
              name: backup.name,
              baseUrl: backup.baseUrl,
              enabled: const Value(false),
              allowSelfSignedCert: Value(backup.allowSelfSignedCert),
            ),
          );
    }
    return map;
  }

  /// Existing collection with [name], or a newly created one. Matching is
  /// by name: backups carry no collection ids.
  Future<int> _ensureCollection(String name) async {
    final existing =
        await (_db.select(_db.collections)
              ..where((t) => t.name.equals(name))
              ..limit(1))
            .getSingleOrNull();
    if (existing != null) return existing.id;
    return _db
        .into(_db.collections)
        .insert(CollectionsCompanion.insert(name: name));
  }

  /// Apply backup data to a specific book. Used for conflicts and pending data.
  Future<void> applyBookData(int bookId, BackupBookEntry entry) async {
    for (final membership in entry.collections) {
      final collectionId = await _ensureCollection(membership.name);
      await _db
          .into(_db.bookCollections)
          .insert(
            BookCollectionsCompanion.insert(
              bookId: bookId,
              collectionId: collectionId,
              position: Value(membership.position),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }

    await _lookupCorrections.merge(
      bookId,
      entry.lookupCorrections,
      replace: true,
    );

    // Update reading progress and overrides.
    await (_db.update(_db.books)..where((t) => t.id.equals(bookId))).write(
      BooksCompanion(
        lastReadCfi: Value(entry.lastReadCfi),
        readProgress: Value(entry.readProgress),
        lastReadAt: Value(entry.lastReadAt),
        // The backup has no place in the server's terms, and the one here is
        // where the book was before: sync would send it.
        lastReadHref: const Value(null),
        lastReadProgression: const Value(null),
        overrideVerticalText: Value(entry.overrideVerticalText),
        overrideReadingDirection: Value(entry.overrideReadingDirection),
        mangaSpreadShift: Value(entry.mangaSpreadShift),
        mangaViewMode: Value(entry.mangaViewMode),
        // Null in a backup from before favorites: keep what the book has.
        isFavorite: Value.absentIfNull(entry.favorite),
      ),
    );
    // Already remapped to this device's connection ids. A new book's
    // lastSyncedAt is null, so its first open does a fresh push/pull.
    if (entry.serverLink case BackupServerLink(
      :final connectionId,
      :final remoteIds,
    )) {
      final ids = ServerConnectionRepository.decodeRemoteIds(remoteIds);
      if (ids != null) {
        await ServerConnectionRepository(
          _db,
        ).linkBook(bookId, connectionId, ids);
      }
    }

    // Insert bookmarks, skip those whose CFI the book has
    final bookmarked = {
      if (entry.bookmarks.isNotEmpty)
        for (final bm in await (_db.select(
          _db.bookmarks,
        )..where((t) => t.bookId.equals(bookId))).get())
          bm.cfi,
    };
    for (final bm in entry.bookmarks) {
      if (!bookmarked.contains(bm.cfi)) {
        await _db
            .into(_db.bookmarks)
            .insert(
              BookmarksCompanion.insert(
                bookId: bookId,
                cfi: bm.cfi,
                progress: Value(bm.progress),
                chapterTitle: Value(bm.chapterTitle),
                userNote: Value(bm.userNote),
                dateAdded: Value(bm.dateAdded),
              ),
            );
      }
    }

    // Insert highlights, skip those whose range the book has
    final highlighted = {
      if (entry.highlights.isNotEmpty)
        for (final hl in await (_db.select(
          _db.highlights,
        )..where((t) => t.bookId.equals(bookId))).get())
          hl.cfiRange,
    };
    for (final hl in entry.highlights) {
      if (!highlighted.contains(hl.cfiRange)) {
        await _db
            .into(_db.highlights)
            .insert(
              HighlightsCompanion.insert(
                bookId: bookId,
                cfiRange: hl.cfiRange,
                selectedText: hl.selectedText,
                color: Value(hl.color),
                userNote: Value(hl.userNote),
                dateAdded: Value(hl.dateAdded),
              ),
            );
      }
    }
  }

  /// Check if a book has user-generated data (progress, bookmarks, highlights).
  Future<bool> _bookHasUserData(Book book) async {
    if (book.readProgress > 0 || book.lastReadCfi != null) return true;

    final bookmarkCount = await (_db.select(
      _db.bookmarks,
    )..where((t) => t.bookId.equals(book.id))).get();
    if (bookmarkCount.isNotEmpty) return true;

    final highlightCount = await (_db.select(
      _db.highlights,
    )..where((t) => t.bookId.equals(book.id))).get();
    return highlightCount.isNotEmpty;
  }

  void _syncPreloadedThemeSettings(Map<String, dynamic> appSettings) {
    final themeMode = appSettings['app.theme_mode'];
    if (themeMode is String) {
      PreloadedAppSettings.setThemeModeFromName(themeMode);
    }

    final colorTheme = appSettings['app.color_theme'];
    if (colorTheme is String) {
      PreloadedAppSettings.setColorThemeName(colorTheme);
    }

    final homeTabs =
        appSettings[SharedPreferencesAppSettingsStorage.homeTabsKey];
    if (homeTabs is String) {
      PreloadedAppSettings.initialHomeTabs = homeTabs;
    }

    final pureBlack =
        appSettings[SharedPreferencesAppSettingsStorage.pureBlackKey];
    if (pureBlack is bool) {
      PreloadedAppSettings.initialPureBlack = pureBlack;
    }
  }

  static Future<void> _writePrefsValue(
    SharedPreferences prefs,
    String key,
    dynamic value,
  ) async {
    if (value is String) {
      await prefs.setString(key, value);
    } else if (value is int) {
      await prefs.setInt(key, value);
    } else if (value is double) {
      await prefs.setDouble(key, value);
    } else if (value is bool) {
      await prefs.setBool(key, value);
    } else if (value is List<String>) {
      await prefs.setStringList(key, value);
    }
  }
}
