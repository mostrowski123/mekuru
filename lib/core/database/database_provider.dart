import 'dart:ffi' show IntPtr, sizeOf;

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/common.dart' show CommonDatabase;

import '../../features/library/data/models/book.dart';
import '../../features/library/data/models/collection.dart';
import '../../features/vocabulary/data/models/saved_word.dart';
import '../../features/dictionary/data/models/dictionary_meta.dart';
import '../../features/dictionary/data/models/dictionary_entry.dart';
import '../../features/dictionary/data/models/dictionary_media.dart';
import '../../features/dictionary/data/services/glossary_parser.dart';
import '../../features/dictionary/data/models/pitch_accent.dart';
import '../../features/dictionary/data/models/frequency.dart';
import '../../features/reader/data/models/bookmark.dart';
import '../../features/reader/data/models/highlight.dart';
import '../../features/backup/data/models/pending_book_data.dart';
import '../../features/stats/data/models/stats_tables.dart';
import '../../features/sync/data/models/server_connection.dart';
import '../../features/vocabulary/data/models/looked_up_word.dart';

part 'database_provider.g.dart';

@DriftDatabase(
  tables: [
    Books,
    SavedWords,
    DictionaryMetas,
    DictionaryEntries,
    PitchAccents,
    Frequencies,
    Bookmarks,
    Highlights,
    PendingBookDatas,
    ReadingSessions,
    WordEvents,
    Collections,
    BookCollections,
    ServerConnections,
    DictionaryMedia,
    LookedUpWords,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  static const Map<String, String> _dictionaryEntriesRepairColumns = {
    'entry_kind':
        "ALTER TABLE dictionary_entries ADD COLUMN entry_kind TEXT NOT NULL DEFAULT 'regular'",
    'kanji_onyomi':
        "ALTER TABLE dictionary_entries ADD COLUMN kanji_onyomi TEXT NOT NULL DEFAULT ''",
    'kanji_kunyomi':
        "ALTER TABLE dictionary_entries ADD COLUMN kanji_kunyomi TEXT NOT NULL DEFAULT ''",
    'definition_tags':
        "ALTER TABLE dictionary_entries ADD COLUMN definition_tags TEXT NOT NULL DEFAULT ''",
    'rules':
        "ALTER TABLE dictionary_entries ADD COLUMN rules TEXT NOT NULL DEFAULT ''",
    'term_tags':
        "ALTER TABLE dictionary_entries ADD COLUMN term_tags TEXT NOT NULL DEFAULT ''",
    'search_text':
        "ALTER TABLE dictionary_entries ADD COLUMN search_text TEXT NOT NULL DEFAULT ''",
  };

  /// primary_writing_mode (schema 9 era) was added to the table definition
  /// without a migration, so databases created before then never got the
  /// column; has_vertical_css (schema 20) relies on this pass by design,
  /// like v18's search_text above.
  static const Map<String, String> _booksRepairColumns = {
    'primary_writing_mode':
        'ALTER TABLE books ADD COLUMN primary_writing_mode TEXT NULL',
    'has_vertical_css':
        'ALTER TABLE books ADD COLUMN has_vertical_css INTEGER NULL '
        'CHECK (has_vertical_css IN (0, 1))',
    // Server sync link columns (schema 23). Repair-only on purpose: the
    // AniList branch also claimed schema 23, so a database can already be
    // at user_version 23 without these — onUpgrade would never add them.
    'server_connection_id':
        'ALTER TABLE books ADD COLUMN server_connection_id INTEGER NULL',
    'remote_ids': 'ALTER TABLE books ADD COLUMN remote_ids TEXT NULL',
    'last_synced_at':
        'ALTER TABLE books ADD COLUMN last_synced_at INTEGER NULL',
    'last_read_href': 'ALTER TABLE books ADD COLUMN last_read_href TEXT NULL',
    'last_read_progression':
        'ALTER TABLE books ADD COLUMN last_read_progression REAL NULL',
    // Free-book source (schema 25), repair-only like v23/v24.
    'source_id': 'ALTER TABLE books ADD COLUMN source_id TEXT NULL',
    // Manga Spread view shift (schema 26), repair-only like v25.
    'manga_spread_shift':
        'ALTER TABLE books ADD COLUMN manga_spread_shift INTEGER NULL '
        'CHECK (manga_spread_shift IN (0, 1))',
    // Favorites (schema 27), repair-only like v26.
    'is_favorite':
        'ALTER TABLE books ADD COLUMN is_favorite INTEGER NOT NULL DEFAULT 0 '
        'CHECK (is_favorite IN (0, 1))',
    // The file a book came from (schema 30), repair-only like v27.
    'source_fingerprint':
        'ALTER TABLE books ADD COLUMN source_fingerprint TEXT NULL',
    // A manga's own view mode (schema 31), repair-only like v30.
    'manga_view_mode': 'ALTER TABLE books ADD COLUMN manga_view_mode TEXT NULL',
  };

  /// Favorite folders (schema 27), repair-only. A database older than
  /// schema 21 gets the column from the v21 createTable instead.
  static const Map<String, String> _collectionsRepairColumns = {
    'is_favorite':
        'ALTER TABLE collections ADD COLUMN is_favorite INTEGER NOT NULL '
        'DEFAULT 0 CHECK (is_favorite IN (0, 1))',
  };

  /// Columns added to server_connections after schema 23 shipped. The table
  /// itself is created by the repair pass (see the schema 23 note in
  /// onUpgrade), so its later columns are repair-only too.
  static const Map<String, String> _serverConnectionsRepairColumns = {
    'allow_self_signed_cert':
        'ALTER TABLE server_connections ADD COLUMN allow_self_signed_cert '
        'INTEGER NOT NULL DEFAULT 0 CHECK (allow_self_signed_cert IN (0, 1))',
  };

  /// Dictionary version (schema 24), repair-only like v18/v20/v23.
  static const Map<String, String> _dictionaryMetasRepairColumns = {
    'revision': 'ALTER TABLE dictionary_metas ADD COLUMN revision TEXT NULL',
  };

  /// The schema this build writes. Static so code that must not open a
  /// database (the boot-time full restore) can still compare versions.
  static const int latestSchemaVersion = 31;

  @override
  int get schemaVersion => latestSchemaVersion;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(dictionaryMetas, dictionaryMetas.sortOrder);
        // Preserve existing display order by using insertion id
        await customStatement('UPDATE dictionary_metas SET sort_order = id');
      }
      if (from < 3) {
        await migrator.addColumn(books, books.readProgress);
      }
      if (from < 4) {
        await migrator.addColumn(books, books.lastReadAt);
      }
      if (from < 5) {
        await migrator.createTable(pitchAccents);
      }
      if (from < 6) {
        await migrator.createTable(frequencies);
      }
      if (from < 7) {
        await migrator.addColumn(dictionaryMetas, dictionaryMetas.isHidden);
        // Hide existing bundled JPDB frequency dictionary
        await customStatement(
          "UPDATE dictionary_metas SET is_hidden = 1 WHERE name = 'JPDBv2\u32D5'",
        );
      }
      if (from < 8) {
        await migrator.addColumn(books, books.language);
        await migrator.addColumn(books, books.pageProgressionDirection);
      }
      if (from < 9) {
        await migrator.addColumn(books, books.overrideVerticalText);
        await migrator.addColumn(books, books.overrideReadingDirection);
      }
      if (from < 10) {
        await migrator.createTable(bookmarks);
        await migrator.createTable(highlights);
      }
      if (from < 11) {
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_expr_dictid ON dictionary_entries (expression, dictionary_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_read_dictid ON dictionary_entries (reading, dictionary_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_freq_expr_read ON frequencies (expression, reading)',
        );
      }
      if (from < 12) {
        await migrator.addColumn(books, books.bookType);
      }
      if (from < 13) {
        await migrator.createTable(pendingBookDatas);
      }
      if (from < 14) {
        await migrator.addColumn(
          dictionaryEntries,
          dictionaryEntries.entryKind,
        );
        await migrator.addColumn(
          dictionaryEntries,
          dictionaryEntries.kanjiOnyomi,
        );
        await migrator.addColumn(
          dictionaryEntries,
          dictionaryEntries.kanjiKunyomi,
        );
      }
      if (from < 15) {
        await migrator.addColumn(
          dictionaryEntries,
          dictionaryEntries.definitionTags,
        );
        await migrator.addColumn(dictionaryEntries, dictionaryEntries.rules);
        await migrator.addColumn(dictionaryEntries, dictionaryEntries.termTags);
      }
      if (from < 16) {
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_pitch_expr_dictid ON pitch_accents (expression, dictionary_id)',
        );
      }
      if (from < 17) {
        final names = await _tableColumnNames('books');
        if (!names.contains('furigana_mode')) {
          await migrator.addColumn(books, books.furiganaMode);
        }
      }
      if (from < 19) {
        await migrator.createTable(readingSessions);
        await migrator.createTable(wordEvents);
        // Backfill vocab history so the growth chart isn't empty on upgrade.
        // Original save context is unknown, hence source 'other'.
        await customStatement(
          "INSERT INTO word_events (kind, expression, source, created_at) "
          "SELECT 'saved', expression, 'other', date_added FROM saved_words",
        );
      }
      if (from < 21) {
        await migrator.createTable(collections);
        await migrator.createTable(bookCollections);
      }
      if (from >= 21 && from < 22) {
        // Only v21 installs need the ALTER: for anything older, the v21
        // createTable above already produced the current shape including
        // position.
        await migrator.addColumn(bookCollections, bookCollections.position);
      }
      // v18 (search_text), v20 (has_vertical_css), v23 (server sync), v24
      // (dictionary revision, dictionary_media), v25 (books.source_id), v26
      // (books.manga_spread_shift), v27 (is_favorite on books and
      // collections), v30's books.source_fingerprint and v31
      // (books.manga_view_mode) have no migration blocks: the repair pass in
      // beforeOpen adds the columns via the repair-column maps and creates
      // the tables, which also covers databases that missed migrations
      // entirely.
      if (from < 28) {
        // Hidden rows are the JPDB frequency copies the user could never
        // switch. Frequency ranks now follow the switch, so list them, on.
        // Their sort_order was never one the user chose (the manager only
        // renumbered the rows it showed) and the list order now picks the
        // rank, so they go after every other row, keeping their own order.
        final last = await customSelect(
          'SELECT MAX(sort_order) AS m FROM dictionary_metas '
          'WHERE is_hidden = 0',
        ).getSingle();
        var next = (last.read<int?>('m') ?? -1) + 1;
        final hidden = await customSelect(
          'SELECT id FROM dictionary_metas WHERE is_hidden = 1 '
          'ORDER BY sort_order, id',
        ).get();
        for (final row in hidden) {
          await customStatement(
            'UPDATE dictionary_metas '
            'SET is_hidden = 0, is_enabled = 1, sort_order = ? WHERE id = ?',
            [next++, row.read<int>('id')],
          );
        }
      }
      if (from < 29) {
        // Each is the start of a longer index, there already or created
        // below, that serves the same lookups.
        for (final index in const [
          'idx_expression',
          'idx_reading',
          'idx_freq_expression',
          'idx_freq_reading',
          'idx_freq_expr_read',
        ]) {
          await customStatement('DROP INDEX IF EXISTS $index');
        }
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_freq_expr_rank ON frequencies '
          '(expression, reading, frequency_rank, dictionary_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_freq_read_rank ON frequencies '
          '(reading, frequency_rank, dictionary_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_freq_very_common ON frequencies '
          '(expression, reading, frequency_rank, dictionary_id) '
          'WHERE frequency_rank <= 5000',
        );
      }
      if (from < 30) {
        await migrator.createTable(lookedUpWords);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_looked_up_recent ON looked_up_words '
          '(last_looked_up_at)',
        );
      }
    },
    beforeOpen: (details) async {
      await _repairMissingColumns(
        'dictionary_entries',
        _dictionaryEntriesRepairColumns,
      );
      await _repairMissingColumns('books', _booksRepairColumns);
      await _repairMissingColumns('collections', _collectionsRepairColumns);
      // CREATE TABLE IF NOT EXISTS — see the schema 23 note above.
      await createMigrator().createTable(serverConnections);
      await _repairMissingColumns(
        'server_connections',
        _serverConnectionsRepairColumns,
      );
      await _repairMissingColumns(
        'dictionary_metas',
        _dictionaryMetasRepairColumns,
      );
      await createMigrator().createTable(dictionaryMedia);
      await _ensureGlossaryFtsIfNeeded();
    },
  );

  Future<Set<String>> _tableColumnNames(String table) async {
    final pragmaRows = await customSelect("PRAGMA table_info('$table')").get();
    return pragmaRows
        .map((row) => row.data['name']?.toString())
        .whereType<String>()
        .toSet();
  }

  Future<void> _repairMissingColumns(
    String table,
    Map<String, String> repairColumns,
  ) async {
    final tableRows = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = '$table'",
    ).get();
    if (tableRows.isEmpty) return;

    final existingColumns = await _tableColumnNames(table);
    for (final entry in repairColumns.entries) {
      if (!existingColumns.contains(entry.key)) {
        await customStatement(entry.value);
      }
    }
  }

  static const String _glossaryFtsTable = 'dictionary_entries_fts';

  /// DDL for the three triggers that keep [_glossaryFtsTable] in sync with
  /// dictionary_entries. Single source of truth: the open path
  /// ([_ensureGlossaryFtsIfNeeded]) and the bulk-import path
  /// ([createGlossaryFtsSyncTriggers]) must never construct different
  /// triggers.
  static const Map<String, String> _glossaryFtsTriggerSql = {
    'ai':
        'CREATE TRIGGER ${_glossaryFtsTable}_ai '
        'AFTER INSERT ON dictionary_entries BEGIN '
        'INSERT INTO $_glossaryFtsTable(rowid, search_text) '
        'VALUES (new.id, new.search_text); '
        'END',
    'ad':
        'CREATE TRIGGER ${_glossaryFtsTable}_ad '
        'AFTER DELETE ON dictionary_entries BEGIN '
        'INSERT INTO $_glossaryFtsTable($_glossaryFtsTable, rowid, search_text) '
        "VALUES ('delete', old.id, old.search_text); "
        'END',
    'au':
        'CREATE TRIGGER ${_glossaryFtsTable}_au '
        'AFTER UPDATE OF search_text ON dictionary_entries BEGIN '
        'INSERT INTO $_glossaryFtsTable($_glossaryFtsTable, rowid, search_text) '
        "VALUES ('delete', old.id, old.search_text); "
        'INSERT INTO $_glossaryFtsTable(rowid, search_text) '
        'VALUES (new.id, new.search_text); '
        'END',
  };

  /// Whether the current-shape glossary FTS index (over search_text)
  /// exists. Bulk import uses this to no-op its FTS handling when the
  /// index is missing or still has the pre-v18 shape.
  Future<bool> hasGlossaryFtsIndex() async {
    final existing = await customSelect(
      "SELECT sql FROM sqlite_master "
      "WHERE type = 'table' AND name = '$_glossaryFtsTable'",
    ).get();
    if (existing.isEmpty) return false;
    final sql = existing.first.data['sql']?.toString() ?? '';
    return sql.contains('search_text');
  }

  /// Drops the three dictionary_entries → FTS sync triggers.
  Future<void> dropGlossaryFtsSyncTriggers() async {
    for (final suffix in _glossaryFtsTriggerSql.keys) {
      await customStatement(
        'DROP TRIGGER IF EXISTS ${_glossaryFtsTable}_$suffix',
      );
    }
  }

  /// (Re)creates the three sync triggers. Idempotent.
  Future<void> createGlossaryFtsSyncTriggers() async {
    await dropGlossaryFtsSyncTriggers();
    for (final sql in _glossaryFtsTriggerSql.values) {
      await customStatement(sql);
    }
  }

  /// Indexes every row of one dictionary into the glossary FTS index in a
  /// single statement — the bulk-import fast path used in place of ~300k
  /// individual _ai trigger firings (measured ~16x cheaper).
  Future<void> indexGlossaryFtsForDictionary(int dictionaryId) {
    return customStatement(
      'INSERT INTO $_glossaryFtsTable(rowid, search_text) '
      'SELECT id, search_text FROM dictionary_entries '
      'WHERE dictionary_id = ?',
      [dictionaryId],
    );
  }

  /// English glossary search runs on an FTS5 index over
  /// dictionary_entries.search_text (external-content: rows live only in
  /// dictionary_entries; triggers keep the index in sync). Created here —
  /// not in a versioned migration — following the repair pattern above, so
  /// it covers fresh installs, upgrades, and in-memory test databases
  /// alike, and heals a lost index.
  ///
  /// An earlier shape of this index tokenized raw glossaries JSON, which
  /// buried single-gloss entries under structured-content markup noise
  /// (bm25 ranked 学校 ~200th for "school"). When that shape is detected,
  /// the index is dropped and recreated over search_text. Rows that
  /// predate the search_text column are filled in later by
  /// [backfillGlossarySearchText] — deliberately NOT here, because
  /// parsing every glossary would block the first open for tens of
  /// seconds on a large dictionary set.
  Future<void> _ensureGlossaryFtsIfNeeded() async {
    if (await hasGlossaryFtsIndex()) {
      await _healMissingGlossaryFtsTriggers();
      return;
    }

    // Missing, or the old shape indexing raw glossaries JSON: replace it.
    await dropGlossaryFtsSyncTriggers();
    await customStatement('DROP TABLE IF EXISTS $_glossaryFtsTable');
    await customStatement(
      'CREATE VIRTUAL TABLE $_glossaryFtsTable USING fts5('
      'search_text, '
      'content=dictionary_entries, '
      'content_rowid=id, '
      "tokenize='porter unicode61')",
    );
    await createGlossaryFtsSyncTriggers();
    await customStatement(
      "INSERT INTO $_glossaryFtsTable($_glossaryFtsTable) VALUES ('rebuild')",
    );
  }

  /// Recreates the sync triggers if any went missing while the index
  /// table itself is current — the safety net against an interrupted or
  /// buggy bulk load committing a trigger-less schema. Restores syncing
  /// of future writes only; deliberately no index rebuild here, which
  /// would stall every open on a large dictionary set.
  Future<void> _healMissingGlossaryFtsTriggers() async {
    final names = _glossaryFtsTriggerSql.keys
        .map((suffix) => "'${_glossaryFtsTable}_$suffix'")
        .join(', ');
    final row = await customSelect(
      "SELECT COUNT(*) AS n FROM sqlite_master "
      "WHERE type = 'trigger' AND name IN ($names)",
    ).getSingle();
    if (row.data['n'] as int == _glossaryFtsTriggerSql.length) return;
    await createGlossaryFtsSyncTriggers();
  }

  /// Fill empty search_text from glossaries for rows that predate the
  /// column (installs upgrading past schema v18). Runs the JSON parsing in
  /// a short-lived background isolate so the UI isolate never blocks.
  ///
  /// Called unawaited from app startup. Safe to call on every launch: it
  /// resumes where it left off if the app was killed mid-backfill, and
  /// once every row is filled it finds nothing in an index of the rows
  /// still waiting. The FTS sync trigger indexes each backfilled row, so no
  /// index rebuild is needed afterwards.
  Future<void> backfillGlossarySearchText() {
    return computeWithDatabase(
      connect: AppDatabase.new,
      computation: (db) => db._backfillSearchText(),
    );
  }

  Future<void> _backfillSearchText() async {
    // search_text is stored behind the glossaries, so a scan for rows still
    // waiting ('') reads every glossary: seconds at each launch on a phone
    // with a large dictionary, holding up the first search. Built once (one
    // such scan), this index holds only the rows still waiting.
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_dictionary_entries_pending_search_text '
      "ON dictionary_entries (id) WHERE search_text = ''",
    );
    // Small pages: each page's UPDATE batch is one write transaction on
    // the shared connection, so its size bounds how long a concurrent
    // search query can stall behind it while the backfill runs.
    var lastId = 0;
    while (true) {
      final rows = await customSelect(
        'SELECT id, glossaries FROM dictionary_entries '
        "WHERE search_text = '' AND glossaries NOT IN ('', '[]') "
        'AND id > ? ORDER BY id LIMIT 500',
        variables: [Variable.withInt(lastId)],
      ).get();
      if (rows.isEmpty) return;
      lastId = rows.last.data['id'] as int;

      await batch((b) {
        for (final row in rows) {
          final id = row.data['id'] as int;
          final searchText = GlossaryParser.searchText(
            row.data['glossaries'] as String,
          );
          b.update(
            dictionaryEntries,
            // '' means "not done yet": nothing to index (unreadable JSON)
            // gets a blank so the row is not read again every launch.
            DictionaryEntriesCompanion(
              searchText: Value(searchText.isEmpty ? ' ' : searchText),
            ),
            where: (t) => t.id.equals(id),
          );
        }
      });
    }
  }

  @visibleForTesting
  Future<void> ensureGlossaryFtsForTesting() => _ensureGlossaryFtsIfNeeded();

  /// Applied to every native sqlite connection the app opens.
  ///
  /// A transient lock from another connection otherwise fails statements
  /// instantly with `SqliteException(5): database is locked` — including the
  /// `PRAGMA user_version` read during the very first open, whose failure
  /// drift caches for the rest of the session (MEKURU-1C). Waiting up to 5s
  /// absorbs transient contention.
  ///
  /// The file is read through a memory map. A dictionary search reads rows
  /// from all over a file of hundreds of megabytes; with nothing in the disk
  /// cache the broadest ones took 5 s without the map and 2 s with it (JMdict
  /// on an emulator). SQLite still writes with ordinary calls. A 32-bit
  /// process has too little address space for it.
  @visibleForTesting
  static void setupNativeConnection(CommonDatabase database) {
    database.execute('PRAGMA busy_timeout = 5000;');
    if (sizeOf<IntPtr>() == 8) {
      database.execute('PRAGMA mmap_size = ${1 << 30};');
    }
  }

  /// The on-disk file drift_flutter creates for [_databaseName] under the
  /// app-support directory. The full backup ships and swaps this file.
  static const databaseFileName = '$_databaseName.sqlite';
  static const _databaseName = 'mekuru_db';

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: _databaseName,
      native: DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
        setup: setupNativeConnection,
      ),
    );
  }
}
