import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/dictionary/data/repositories/dictionary_repository.dart';
import 'package:mekuru/features/dictionary/data/services/dictionary_query_service.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/library/data/repositories/collection_repository.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;

void main() {
  test(
    'migrates dictionary entries to schema version 15 without data loss',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'mekuru_migration_',
      );
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = File('${tempDir.path}/mekuru.sqlite');

      final seedDb = AppDatabase(NativeDatabase(dbFile));
      final repo = DictionaryRepository(seedDb);
      final dictionaryId = await repo.insertDictionary('TestDict');
      await repo.batchInsertEntries([
        DictionaryEntriesCompanion.insert(
          expression: '食べる',
          reading: const Value('たべる'),
          glossaries: '["to eat"]',
          dictionaryId: dictionaryId,
        ),
      ]);
      await seedDb.close();

      final legacyDb = sqlite.sqlite3.open(dbFile.path);
      legacyDb.execute('PRAGMA user_version = 14;');
      legacyDb.execute(
        'ALTER TABLE dictionary_entries RENAME TO dictionary_entries_old;',
      );
      legacyDb.execute('''
      CREATE TABLE dictionary_entries (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        expression TEXT NOT NULL,
        reading TEXT NOT NULL DEFAULT '',
        entry_kind TEXT NOT NULL DEFAULT 'regular',
        kanji_onyomi TEXT NOT NULL DEFAULT '',
        kanji_kunyomi TEXT NOT NULL DEFAULT '',
        glossaries TEXT NOT NULL,
        dictionary_id INTEGER NOT NULL
      );
    ''');
      legacyDb.execute('''
      INSERT INTO dictionary_entries (
        id,
        expression,
        reading,
        entry_kind,
        kanji_onyomi,
        kanji_kunyomi,
        glossaries,
        dictionary_id
      )
      SELECT
        id,
        expression,
        reading,
        entry_kind,
        kanji_onyomi,
        kanji_kunyomi,
        glossaries,
        dictionary_id
      FROM dictionary_entries_old;
    ''');
      legacyDb.execute('DROP TABLE dictionary_entries_old;');
      legacyDb.execute(
        'CREATE INDEX idx_expression ON dictionary_entries (expression);',
      );
      legacyDb.execute(
        'CREATE INDEX idx_reading ON dictionary_entries (reading);',
      );
      legacyDb.execute(
        'CREATE INDEX idx_expr_dictid ON dictionary_entries (expression, dictionary_id);',
      );
      legacyDb.execute(
        'CREATE INDEX idx_read_dictid ON dictionary_entries (reading, dictionary_id);',
      );
      legacyDb.close();

      final migratedDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(migratedDb.close);

      final entries = await migratedDb
          .select(migratedDb.dictionaryEntries)
          .get();
      expect(entries, hasLength(1));
      expect(entries.single.expression, '食べる');
      expect(entries.single.reading, 'たべる');
      expect(entries.single.glossaries, '["to eat"]');
      expect(entries.single.definitionTags, isEmpty);
      expect(entries.single.rules, isEmpty);
      expect(entries.single.termTags, isEmpty);
    },
  );

  test(
    'repairs missing dictionary entry columns when user_version is already 15',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'mekuru_schema_repair_',
      );
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = File('${tempDir.path}/mekuru.sqlite');

      final seedDb = AppDatabase(NativeDatabase(dbFile));
      final repo = DictionaryRepository(seedDb);
      final dictionaryId = await repo.insertDictionary('RepairDict');
      await repo.batchInsertEntries([
        DictionaryEntriesCompanion.insert(
          expression: '食べる',
          reading: const Value('たべる'),
          glossaries: '["to eat"]',
          dictionaryId: dictionaryId,
        ),
      ]);
      await seedDb.close();

      final brokenDb = sqlite.sqlite3.open(dbFile.path);
      brokenDb.execute('PRAGMA user_version = 15;');
      brokenDb.execute(
        'ALTER TABLE dictionary_entries RENAME TO dictionary_entries_old;',
      );
      brokenDb.execute('''
      CREATE TABLE dictionary_entries (
        id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        expression TEXT NOT NULL,
        reading TEXT NOT NULL DEFAULT '',
        glossaries TEXT NOT NULL,
        dictionary_id INTEGER NOT NULL
      );
    ''');
      brokenDb.execute('''
      INSERT INTO dictionary_entries (
        id,
        expression,
        reading,
        glossaries,
        dictionary_id
      )
      SELECT
        id,
        expression,
        reading,
        glossaries,
        dictionary_id
      FROM dictionary_entries_old;
    ''');
      brokenDb.execute('DROP TABLE dictionary_entries_old;');
      brokenDb.close();

      final repairedDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(repairedDb.close);
      final repairedRepo = DictionaryRepository(repairedDb);

      final entries = await repairedDb
          .select(repairedDb.dictionaryEntries)
          .get();
      expect(entries, hasLength(1));
      expect(entries.single.expression, '食べる');
      expect(entries.single.definitionTags, isEmpty);
      expect(entries.single.rules, isEmpty);
      expect(entries.single.termTags, isEmpty);

      await repairedRepo.batchInsertEntries([
        DictionaryEntriesCompanion.insert(
          expression: '飲む',
          reading: const Value('のむ'),
          definitionTags: const Value('v5'),
          rules: const Value('vi'),
          termTags: const Value('P'),
          glossaries: '["to drink"]',
          dictionaryId: dictionaryId,
        ),
      ]);

      final repairedEntries = await repairedDb
          .select(repairedDb.dictionaryEntries)
          .get();
      expect(repairedEntries, hasLength(2));
    },
  );

  test(
    'adds the pitch expression+dictionary index when migrating to schema 16',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'mekuru_pitch_index_',
      );
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = File('${tempDir.path}/mekuru.sqlite');

      final seedDb = AppDatabase(NativeDatabase(dbFile));
      final repo = DictionaryRepository(seedDb);
      final dictionaryId = await repo.insertDictionary('PitchDict');
      await seedDb
          .into(seedDb.pitchAccents)
          .insert(
            PitchAccentsCompanion.insert(
              expression: '食べる',
              reading: const Value('たべる'),
              downstepPosition: 2,
              dictionaryId: dictionaryId,
            ),
          );
      await seedDb.close();

      final legacyDb = sqlite.sqlite3.open(dbFile.path);
      legacyDb.execute('PRAGMA user_version = 15;');
      legacyDb.execute('DROP INDEX IF EXISTS idx_pitch_expr_dictid;');
      legacyDb.close();

      final migratedDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(migratedDb.close);

      final indexRows = await migratedDb
          .customSelect("PRAGMA index_list('pitch_accents')")
          .get();
      final indexNames = indexRows
          .map((row) => row.data['name']?.toString())
          .whereType<String>()
          .toSet();

      expect(indexNames, contains('idx_pitch_expr_dictid'));
    },
  );

  test(
    'backfills word_events from saved_words when migrating to schema 19',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'mekuru_word_events_backfill_',
      );
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = File('${tempDir.path}/mekuru.sqlite');

      final firstSavedAt = DateTime(2024, 3, 4, 5, 6, 7);
      final secondSavedAt = DateTime(2024, 5, 6, 7, 8, 9);

      final seedDb = AppDatabase(NativeDatabase(dbFile));
      await seedDb
          .into(seedDb.savedWords)
          .insert(
            SavedWordsCompanion.insert(
              expression: '食べる',
              reading: const Value('たべる'),
              glossaries: '["to eat"]',
              dateAdded: Value(firstSavedAt),
            ),
          );
      await seedDb
          .into(seedDb.savedWords)
          .insert(
            SavedWordsCompanion.insert(
              expression: '飲む',
              reading: const Value('のむ'),
              glossaries: '["to drink"]',
              dateAdded: Value(secondSavedAt),
            ),
          );
      await seedDb.close();

      // Rewind to the pre-stats schema: v18 had neither stats table.
      final legacyDb = sqlite.sqlite3.open(dbFile.path);
      legacyDb.execute('PRAGMA user_version = 18;');
      legacyDb.execute('DROP TABLE IF EXISTS word_events;');
      legacyDb.execute('DROP TABLE IF EXISTS reading_sessions;');
      legacyDb.close();

      final migratedDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(migratedDb.close);

      final events = await (migratedDb.select(
        migratedDb.wordEvents,
      )..orderBy([(t) => OrderingTerm(expression: t.createdAt)])).get();

      expect(events, hasLength(2));
      expect(events.map((e) => e.expression), ['食べる', '飲む']);
      expect(events.every((e) => e.kind == 'saved'), isTrue);
      expect(events.every((e) => e.source == 'other'), isTrue);
      expect(events.first.createdAt, firstSavedAt);
      expect(events.last.createdAt, secondSavedAt);

      final sessionCount = await migratedDb
          .customSelect('SELECT COUNT(*) AS c FROM reading_sessions')
          .getSingle();
      expect(sessionCount.data['c'], 0);
    },
  );

  test(
    'adds has_vertical_css and repairs primary_writing_mode at schema 20',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'mekuru_vertical_css_',
      );
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = File('${tempDir.path}/mekuru.sqlite');

      final seedDb = AppDatabase(NativeDatabase(dbFile));
      await seedDb
          .into(seedDb.books)
          .insert(
            BooksCompanion.insert(title: '吾輩は猫である', filePath: '/books/neko'),
          );
      await seedDb.close();

      // Rewind to v19 and also drop primary_writing_mode to simulate a
      // database that predates the (migration-less) schema-9-era column.
      // Both columns come back via the beforeOpen repair pass
      // (_booksRepairColumns), not a versioned migration block.
      final legacyDb = sqlite.sqlite3.open(dbFile.path);
      legacyDb.execute('PRAGMA user_version = 19;');
      legacyDb.execute('ALTER TABLE books DROP COLUMN has_vertical_css;');
      legacyDb.execute('ALTER TABLE books DROP COLUMN primary_writing_mode;');
      legacyDb.close();

      final migratedDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(migratedDb.close);

      final book = await migratedDb.select(migratedDb.books).getSingle();
      expect(book.title, '吾輩は猫である');
      expect(book.hasVerticalCss, null);
      expect(book.primaryWritingMode, null);

      // Both columns must be insertable after the migration.
      await migratedDb
          .into(migratedDb.books)
          .insert(
            BooksCompanion.insert(
              title: '坊っちゃん',
              filePath: '/books/botchan',
              primaryWritingMode: const Value('vertical-rl'),
              hasVerticalCss: const Value(true),
            ),
          );
    },
  );

  test('creates collections tables when migrating to schema 21', () async {
    final tempDir = await Directory.systemTemp.createTemp(
      'mekuru_collections_',
    );
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final dbFile = File('${tempDir.path}/mekuru.sqlite');

    final seedDb = AppDatabase(NativeDatabase(dbFile));
    await seedDb
        .into(seedDb.books)
        .insert(
          BooksCompanion.insert(title: '吾輩は猫である', filePath: '/books/neko'),
        );
    await seedDb.close();

    // Rewind to v20: drop the collections tables (no-ops on a database that
    // predates them).
    final legacyDb = sqlite.sqlite3.open(dbFile.path);
    legacyDb.execute('PRAGMA user_version = 20;');
    legacyDb.execute('DROP TABLE IF EXISTS book_collections;');
    legacyDb.execute('DROP TABLE IF EXISTS collections;');
    legacyDb.close();

    final migratedDb = AppDatabase(NativeDatabase(dbFile));
    addTearDown(migratedDb.close);

    await migratedDb.customStatement(
      "INSERT INTO collections (name) VALUES ('Novels')",
    );
    await migratedDb.customStatement(
      'INSERT INTO book_collections (book_id, collection_id) VALUES (1, 1)',
    );
    final memberCount = await migratedDb
        .customSelect('SELECT COUNT(*) AS c FROM book_collections')
        .getSingle();
    expect(memberCount.data['c'], 1);

    // The table is created in today's shape, so the schema 27 repair pass
    // must find is_favorite there and not add it a second time.
    final novels = await migratedDb.select(migratedDb.collections).getSingle();
    expect(novels.isFavorite, isFalse);
  });

  test('adds book_collections.position when migrating to schema 22', () async {
    final tempDir = await Directory.systemTemp.createTemp('mekuru_position_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final dbFile = File('${tempDir.path}/mekuru.sqlite');

    final seedDb = AppDatabase(NativeDatabase(dbFile));
    await seedDb
        .into(seedDb.books)
        .insert(
          BooksCompanion.insert(title: '吾輩は猫である', filePath: '/books/neko'),
        );
    await seedDb.close();

    // Rewind to v21: recreate book_collections without the position column,
    // exactly as a v21 install (the parallel test build) has it.
    final legacyDb = sqlite.sqlite3.open(dbFile.path);
    legacyDb.execute('PRAGMA user_version = 21;');
    legacyDb.execute('DROP TABLE book_collections;');
    legacyDb.execute('''
      CREATE TABLE book_collections (
        book_id INTEGER NOT NULL,
        collection_id INTEGER NOT NULL,
        PRIMARY KEY (book_id, collection_id)
      );
    ''');
    legacyDb.execute("INSERT INTO collections (name) VALUES ('Novels');");
    legacyDb.execute(
      'INSERT INTO book_collections (book_id, collection_id) VALUES (1, 1);',
    );
    legacyDb.close();

    final migratedDb = AppDatabase(NativeDatabase(dbFile));
    addTearDown(migratedDb.close);

    // The pre-existing membership survives and reads position 0.
    final row = await migratedDb
        .customSelect('SELECT position FROM book_collections')
        .getSingle();
    expect(row.data['position'], 0);
  });

  test('adds server sync table and book link columns at schema 23', () async {
    final tempDir = await Directory.systemTemp.createTemp('mekuru_sync_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final dbFile = File('${tempDir.path}/mekuru.sqlite');

    final seedDb = AppDatabase(NativeDatabase(dbFile));
    await seedDb
        .into(seedDb.books)
        .insert(
          BooksCompanion.insert(
            title: '坊っちゃん',
            filePath: '/books/botchan',
            lastReadCfi: const Value('epubcfi(/6/4!/4/2/1:0)'),
            readProgress: const Value(0.42),
          ),
        );
    await seedDb.close();

    // Rewind to v22: drop the sync table and the five link columns.
    final legacyDb = sqlite.sqlite3.open(dbFile.path);
    legacyDb.execute('PRAGMA user_version = 22;');
    legacyDb.execute('DROP TABLE server_connections;');
    for (final column in [
      'server_connection_id',
      'remote_ids',
      'last_synced_at',
      'last_read_href',
      'last_read_progression',
    ]) {
      legacyDb.execute('ALTER TABLE books DROP COLUMN $column;');
    }
    legacyDb.close();

    final migratedDb = AppDatabase(NativeDatabase(dbFile));
    addTearDown(migratedDb.close);

    // Existing row survives with all data; new link columns read as null.
    final book = await migratedDb.select(migratedDb.books).getSingle();
    expect(book.title, '坊っちゃん');
    expect(book.lastReadCfi, 'epubcfi(/6/4!/4/2/1:0)');
    expect(book.readProgress, 0.42);
    expect(book.serverConnectionId, null);
    expect(book.remoteIds, null);
    expect(book.lastSyncedAt, null);
    expect(book.lastReadHref, null);
    expect(book.lastReadProgression, null);

    final connections = await migratedDb
        .select(migratedDb.serverConnections)
        .get();
    expect(connections, isEmpty);
  });

  test(
    'adds dictionary revision, index url and media table at schema 24',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('mekuru_media_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = File('${tempDir.path}/mekuru.sqlite');
      final seedDb = AppDatabase(NativeDatabase(dbFile));
      await DictionaryRepository(
        seedDb,
      ).insertDictionary('JMdict [2026-09-01]');
      await seedDb.close();

      // Rewind to v23: no media table, no revision column.
      final legacyDb = sqlite.sqlite3.open(dbFile.path);
      legacyDb.execute('PRAGMA user_version = 23;');
      legacyDb.execute('DROP TABLE dictionary_media;');
      legacyDb.execute('ALTER TABLE dictionary_metas DROP COLUMN revision;');
      legacyDb.close();

      final migratedDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(migratedDb.close);
      final repo = DictionaryRepository(migratedDb);

      final meta = (await repo.getAllDictionaries()).single;
      expect(meta.name, 'JMdict [2026-09-01]');
      expect(meta.revision, null);

      // Missing nullable columns read back as null, so write through them.
      await (migratedDb.update(
        migratedDb.dictionaryMetas,
      )..where((t) => t.id.equals(meta.id))).write(
        const DictionaryMetasCompanion(revision: Value('JMdict.2026-10-03')),
      );
      final updated = (await repo.getAllDictionaries()).single;
      expect(updated.revision, 'JMdict.2026-10-03');

      await repo.insertMedia(meta.id, [
        ('img/a.png', Uint8List.fromList([7])),
      ]);
      expect(await repo.getMedia(meta.id, 'img/a.png'), [7]);
    },
  );

  test('adds books.source_id at schema 25', () async {
    final tempDir = await Directory.systemTemp.createTemp('mekuru_source_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final dbFile = File('${tempDir.path}/mekuru.sqlite');
    final seedDb = AppDatabase(NativeDatabase(dbFile));
    final bookId = await seedDb
        .into(seedDb.books)
        .insert(BooksCompanion.insert(title: '夢', filePath: '/books/1'));
    await seedDb.close();

    // Rewind to v24: no source_id column.
    final legacyDb = sqlite.sqlite3.open(dbFile.path);
    legacyDb.execute('PRAGMA user_version = 24;');
    legacyDb.execute('ALTER TABLE books DROP COLUMN source_id;');
    legacyDb.close();

    final migratedDb = AppDatabase(NativeDatabase(dbFile));
    addTearDown(migratedDb.close);
    final repo = BookRepository(migratedDb);
    expect((await repo.getBookById(bookId))!.sourceId, null);

    // Missing nullable columns read back as null, so write through them.
    await (migratedDb.update(migratedDb.books)
          ..where((b) => b.id.equals(bookId)))
        .write(const BooksCompanion(sourceId: Value('aozora:1567')));
    expect((await repo.getBookById(bookId))!.sourceId, 'aozora:1567');
  });

  test('adds books.manga_spread_shift at schema 26', () async {
    final tempDir = await Directory.systemTemp.createTemp('mekuru_shift_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final dbFile = File('${tempDir.path}/mekuru.sqlite');
    final seedDb = AppDatabase(NativeDatabase(dbFile));
    final bookId = await seedDb
        .into(seedDb.books)
        .insert(BooksCompanion.insert(title: '漫画', filePath: '/books/1'));
    await seedDb.close();

    // Rewind to v25: no manga_spread_shift column.
    final legacyDb = sqlite.sqlite3.open(dbFile.path);
    legacyDb.execute('PRAGMA user_version = 25;');
    legacyDb.execute('ALTER TABLE books DROP COLUMN manga_spread_shift;');
    legacyDb.close();

    final migratedDb = AppDatabase(NativeDatabase(dbFile));
    addTearDown(migratedDb.close);
    final repo = BookRepository(migratedDb);
    expect((await repo.getBookById(bookId))!.mangaSpreadShift, null);

    await repo.updateMangaSpreadShift(bookId, true);
    expect((await repo.getBookById(bookId))!.mangaSpreadShift, isTrue);
  });

  test('adds books.manga_view_mode at schema 31', () async {
    final tempDir = await Directory.systemTemp.createTemp('mekuru_view_mode_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final dbFile = File('${tempDir.path}/mekuru.sqlite');
    final seedDb = AppDatabase(NativeDatabase(dbFile));
    final bookId = await seedDb
        .into(seedDb.books)
        .insert(BooksCompanion.insert(title: '漫画', filePath: '/books/1'));
    await seedDb.close();

    // Rewind to v30: no manga_view_mode column.
    final legacyDb = sqlite.sqlite3.open(dbFile.path);
    legacyDb.execute('PRAGMA user_version = 30;');
    legacyDb.execute('ALTER TABLE books DROP COLUMN manga_view_mode;');
    legacyDb.close();

    final migratedDb = AppDatabase(NativeDatabase(dbFile));
    addTearDown(migratedDb.close);
    final repo = BookRepository(migratedDb);
    expect((await repo.getBookById(bookId))!.mangaViewMode, null);

    await repo.updateMangaViewMode(bookId, 'scroll');
    expect((await repo.getBookById(bookId))!.mangaViewMode, 'scroll');
  });

  test('adds is_favorite to books and collections at schema 27', () async {
    final tempDir = await Directory.systemTemp.createTemp('mekuru_favorite_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final dbFile = File('${tempDir.path}/mekuru.sqlite');
    final seedDb = AppDatabase(NativeDatabase(dbFile));
    final bookId = await seedDb
        .into(seedDb.books)
        .insert(BooksCompanion.insert(title: 'Book', filePath: '/books/1'));
    final collectionId = await CollectionRepository(
      seedDb,
    ).createCollection('Series');
    await seedDb.close();

    // Rewind to v26: neither table has is_favorite.
    final legacyDb = sqlite.sqlite3.open(dbFile.path);
    legacyDb.execute('PRAGMA user_version = 26;');
    legacyDb.execute('ALTER TABLE books DROP COLUMN is_favorite;');
    legacyDb.execute('ALTER TABLE collections DROP COLUMN is_favorite;');
    legacyDb.close();

    final migratedDb = AppDatabase(NativeDatabase(dbFile));
    addTearDown(migratedDb.close);
    final books = BookRepository(migratedDb);
    final collections = CollectionRepository(migratedDb);
    Future<bool> folderIsFavorite() async =>
        (await migratedDb.select(migratedDb.collections).getSingle())
            .isFavorite;

    // Rows that predate the column are not favorites.
    expect((await books.getBookById(bookId))!.isFavorite, isFalse);
    expect(await folderIsFavorite(), isFalse);

    await books.setFavorite(bookId, true);
    await collections.setFavorite(collectionId, true);
    expect((await books.getBookById(bookId))!.isFavorite, isTrue);
    expect(await folderIsFavorite(), isTrue);

    await books.setFavorite(bookId, false);
    await collections.setFavorite(collectionId, false);
    expect((await books.getBookById(bookId))!.isFavorite, isFalse);
    expect(await folderIsFavorite(), isFalse);
  });

  test('lists and switches on hidden dictionaries at schema 28', () async {
    final tempDir = await Directory.systemTemp.createTemp('mekuru_hidden_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final dbFile = File('${tempDir.path}/mekuru.sqlite');
    final seedDb = AppDatabase(NativeDatabase(dbFile));
    final seedRepo = DictionaryRepository(seedDb);
    final jpdbId = await seedRepo.insertDictionary('JPDB');
    final offId = await seedRepo.insertDictionary('Switched off');
    await seedRepo.toggleDictionary(offId, isEnabled: false);
    await seedDb.close();

    // Rewind to v27, the frequency dictionary hidden and off the way the
    // JPDB download left it.
    final legacyDb = sqlite.sqlite3.open(dbFile.path);
    legacyDb.execute('PRAGMA user_version = 27;');
    legacyDb.execute(
      'UPDATE dictionary_metas SET is_hidden = 1, is_enabled = 0 '
      'WHERE id = $jpdbId;',
    );
    legacyDb.close();

    final migratedDb = AppDatabase(NativeDatabase(dbFile));
    addTearDown(migratedDb.close);
    final repo = DictionaryRepository(migratedDb);

    expect(
      [
        for (final d in await repo.watchAllDictionaries().first)
          (d.name, d.isEnabled, d.isHidden),
      ],
      // A dictionary the user switched off stays off; JPDB joins the end.
      [('Switched off', false, false), ('JPDB', true, false)],
    );
  });

  group('schema 28 puts the unhidden dictionaries last', () {
    late Directory tempDir;
    late File dbFile;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('mekuru_hidden_order_');
      dbFile = File('${tempDir.path}/mekuru.sqlite');
    });

    tearDown(() async {
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    });

    AppDatabase openFile() => AppDatabase(NativeDatabase(dbFile));

    /// Rewinds the seeded database to v27 with [hiddenIds] hidden and off,
    /// the way the JPDB download left its row, and opens it.
    Future<AppDatabase> migrate(List<int> hiddenIds) async {
      final legacyDb = sqlite.sqlite3.open(dbFile.path);
      legacyDb.execute('PRAGMA user_version = 27;');
      for (final id in hiddenIds) {
        legacyDb.execute(
          'UPDATE dictionary_metas SET is_hidden = 1, is_enabled = 0 '
          'WHERE id = $id;',
        );
      }
      legacyDb.close();
      final migratedDb = openFile();
      addTearDown(migratedDb.close);
      return migratedDb;
    }

    Future<Map<String, (int, bool)>> orderAndSwitch(AppDatabase db) async => {
      for (final d in await DictionaryRepository(db).getAllDictionaries())
        d.name: (d.sortOrder, d.isEnabled),
    };

    test('below the frequency dictionary the user ordered, which keeps '
        'setting the rank', () async {
      final seedDb = openFile();
      final seedRepo = DictionaryRepository(seedDb);
      final wordsId = await seedRepo.insertDictionary('Dict A');
      final jpdbId = await seedRepo.insertDictionary('JPDB');
      final ownId = await seedRepo.insertDictionary('My frequency list');
      await seedRepo.batchInsertEntries([
        DictionaryEntriesCompanion.insert(
          expression: '私',
          reading: const Value('わたし'),
          glossaries: '["I"]',
          dictionaryId: wordsId,
        ),
      ]);
      await seedRepo.batchInsertFrequencies([
        FrequenciesCompanion.insert(
          expression: '私',
          reading: const Value('わたし'),
          frequencyRank: 32,
          dictionaryId: jpdbId,
        ),
        FrequenciesCompanion.insert(
          expression: '私',
          reading: const Value('わたし'),
          frequencyRank: 700,
          dictionaryId: ownId,
        ),
      ]);
      // 1.74.5's dictionary manager renumbered only the rows it showed, so
      // the user's own list now ties with the hidden JPDB row.
      await seedRepo.reorderDictionaries([wordsId, ownId]);
      await seedDb.close();

      final migratedDb = await migrate([jpdbId]);

      final results = await DictionaryQueryService(
        migratedDb,
      ).searchLookupWithSource('私');
      expect(results.single.frequencyRank, 700);
      final rows = await orderAndSwitch(migratedDb);
      expect(rows['JPDB']!.$2, isTrue);
      expect(rows['JPDB']!.$1, greaterThan(rows['Dict A']!.$1));
      expect(rows['JPDB']!.$1, greaterThan(rows['My frequency list']!.$1));
      final visible = await DictionaryRepository(
        migratedDb,
      ).watchAllDictionaries().first;
      expect(visible.map((d) => d.name), [
        'Dict A',
        'My frequency list',
        'JPDB',
      ]);
    });

    test('two of them keep their order, after every other row, with no '
        'tie', () async {
      final seedDb = openFile();
      final seedRepo = DictionaryRepository(seedDb);
      final aId = await seedRepo.insertDictionary('A');
      final firstId = await seedRepo.insertDictionary('Hidden 1');
      final secondId = await seedRepo.insertDictionary('Hidden 2');
      final bId = await seedRepo.insertDictionary('B');
      await seedRepo.reorderDictionaries([aId, bId]);
      await (seedDb.update(seedDb.dictionaryMetas)
            ..where((t) => t.id.isIn([firstId, secondId])))
          .write(const DictionaryMetasCompanion(sortOrder: Value(1)));
      await seedDb.close();

      final migratedDb = await migrate([secondId, firstId]);

      final rows = await orderAndSwitch(migratedDb);
      expect(rows['A'], (0, true));
      expect(rows['B'], (1, true));
      expect(rows['Hidden 1'], (2, true));
      expect(rows['Hidden 2'], (3, true));
    });

    test('a database with nothing hidden is left as it was', () async {
      final seedDb = openFile();
      final seedRepo = DictionaryRepository(seedDb);
      await seedRepo.insertDictionary('A', sortOrder: 4);
      final offId = await seedRepo.insertDictionary('B', sortOrder: 9);
      await seedRepo.insertDictionary('C', sortOrder: 4);
      await seedRepo.toggleDictionary(offId, isEnabled: false);
      final before = await orderAndSwitch(seedDb);
      await seedDb.close();

      final migratedDb = await migrate([]);

      expect(await orderAndSwitch(migratedDb), before);
    });
  });

  test(
    'heals a schema 23 database that never ran the server sync DDL',
    () async {
      // Another branch also claimed schema 23, so a database can sit at
      // user_version 23 without this table and these columns; onUpgrade
      // will never run for it, so the beforeOpen repair pass must.
      final tempDir = await Directory.systemTemp.createTemp('mekuru_sync23_');
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = File('${tempDir.path}/mekuru.sqlite');

      final seedDb = AppDatabase(NativeDatabase(dbFile));
      await seedDb
          .into(seedDb.books)
          .insert(
            BooksCompanion.insert(title: '坊っちゃん', filePath: '/books/botchan'),
          );
      await seedDb.close();

      final strippedDb = sqlite.sqlite3.open(dbFile.path);
      strippedDb.execute('DROP TABLE server_connections;');
      for (final column in [
        'server_connection_id',
        'remote_ids',
        'last_synced_at',
        'last_read_href',
        'last_read_progression',
      ]) {
        strippedDb.execute('ALTER TABLE books DROP COLUMN $column;');
      }
      strippedDb.execute('PRAGMA user_version = 23;');
      strippedDb.close();

      final healedDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(healedDb.close);

      expect(await healedDb.select(healedDb.serverConnections).get(), isEmpty);

      // A missing nullable column silently reads as null, so prove the link
      // columns exist by writing through them.
      final connectionId = await healedDb
          .into(healedDb.serverConnections)
          .insert(
            ServerConnectionsCompanion.insert(
              serverType: 'komga',
              name: 'Home',
              baseUrl: 'http://komga.local',
            ),
          );
      final book = await healedDb.select(healedDb.books).getSingle();
      await (healedDb.update(
        healedDb.books,
      )..where((t) => t.id.equals(book.id))).write(
        BooksCompanion(
          serverConnectionId: Value(connectionId),
          remoteIds: const Value('{"bookId":"abc"}'),
          lastSyncedAt: Value(DateTime.utc(2026, 9, 2)),
          lastReadHref: const Value('ch1.xhtml'),
          lastReadProgression: const Value(0.5),
        ),
      );
      final linked = await healedDb.select(healedDb.books).getSingle();
      expect(linked.serverConnectionId, connectionId);
      expect(linked.remoteIds, '{"bookId":"abc"}');
      expect(linked.lastReadHref, 'ch1.xhtml');
      expect(linked.lastReadProgression, 0.5);
    },
  );

  test(
    'adds allow_self_signed_cert to an existing server_connections table',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'mekuru_self_signed_',
      );
      addTearDown(() async {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      });

      final dbFile = File('${tempDir.path}/mekuru.sqlite');
      final seedDb = AppDatabase(NativeDatabase(dbFile));
      await seedDb.select(seedDb.serverConnections).get(); // creates the file
      await seedDb.close();

      // The table as schema 23 shipped it, holding one connection.
      final legacyDb = sqlite.sqlite3.open(dbFile.path);
      legacyDb.execute('DROP TABLE server_connections;');
      legacyDb.execute(
        'CREATE TABLE "server_connections" ('
        '"id" INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT, '
        '"server_type" TEXT NOT NULL, "name" TEXT NOT NULL, '
        '"base_url" TEXT NOT NULL, '
        '"enabled" INTEGER NOT NULL DEFAULT 1 CHECK ("enabled" IN (0, 1)), '
        '"created_at" INTEGER NOT NULL '
        "DEFAULT (CAST(strftime('%s', CURRENT_TIMESTAMP) AS INTEGER)));",
      );
      legacyDb.execute(
        "INSERT INTO server_connections (server_type, name, base_url) "
        "VALUES ('kavita', 'Home', 'https://nas.lan:5000');",
      );
      legacyDb.execute('PRAGMA user_version = 23;');
      legacyDb.close();

      final healedDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(healedDb.close);

      final connection = await healedDb
          .select(healedDb.serverConnections)
          .getSingle();
      expect(connection.name, 'Home');
      expect(connection.allowSelfSignedCert, isFalse);

      await healedDb
          .update(healedDb.serverConnections)
          .write(
            const ServerConnectionsCompanion(allowSelfSignedCert: Value(true)),
          );
      final updated = await healedDb
          .select(healedDb.serverConnections)
          .getSingle();
      expect(updated.allowSelfSignedCert, isTrue);
    },
  );

  test(
    'adds the lookup history at schema 30, as a fresh install has it',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('mekuru_history_');
      addTearDown(() => tempDir.delete(recursive: true));
      final dbFile = File('${tempDir.path}/mekuru.sqlite');

      Set<String> schema() {
        final raw = sqlite.sqlite3.open(dbFile.path);
        final found = {
          for (final row in raw.select(
            "SELECT name FROM sqlite_master WHERE tbl_name = 'looked_up_words'",
          ))
            row['name'] as String,
        };
        raw.close();
        return found;
      }

      final seedDb = AppDatabase(NativeDatabase(dbFile));
      await seedDb
          .into(seedDb.savedWords)
          .insert(
            SavedWordsCompanion.insert(expression: '猫', glossaries: '[]'),
          );
      await seedDb.close();
      final fresh = schema();

      final legacyDb = sqlite.sqlite3.open(dbFile.path);
      legacyDb.execute('DROP TABLE looked_up_words');
      legacyDb.execute('ALTER TABLE books DROP COLUMN source_fingerprint');
      legacyDb.execute('PRAGMA user_version = 29');
      legacyDb.close();
      expect(schema(), isEmpty);

      final migratedDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(migratedDb.close);
      expect(await migratedDb.select(migratedDb.lookedUpWords).get(), isEmpty);
      expect(
        (await migratedDb.select(migratedDb.savedWords).getSingle()).expression,
        '猫',
      );
      expect(await migratedDb.select(migratedDb.books).get(), isEmpty);
      expect(schema(), fresh);
      expect(fresh, contains('idx_looked_up_recent'));
    },
  );

  test(
    'swaps the duplicate dictionary indexes for ones on frequency',
    () async {
      final tempDir = await Directory.systemTemp.createTemp('mekuru_indexes_');
      addTearDown(() => tempDir.delete(recursive: true));
      final dbFile = File('${tempDir.path}/mekuru.sqlite');

      Map<String, String> indexes() {
        final raw = sqlite.sqlite3.open(dbFile.path);
        final found = {
          for (final row in raw.select(
            "SELECT name, sql FROM sqlite_master WHERE type = 'index' "
            "AND tbl_name IN ('dictionary_entries', 'frequencies')",
          ))
            row['name'] as String: row['sql'] as String,
        };
        raw.close();
        return found;
      }

      final seedDb = AppDatabase(NativeDatabase(dbFile));
      final repo = DictionaryRepository(seedDb);
      final dictionaryId = await repo.insertDictionary('Dict');
      await repo.batchInsertEntries([
        DictionaryEntriesCompanion.insert(
          expression: '時間',
          reading: const Value('じかん'),
          glossaries: '["time"]',
          dictionaryId: dictionaryId,
        ),
      ]);
      await repo.batchInsertFrequencies([
        FrequenciesCompanion.insert(
          expression: '時間',
          reading: const Value('じかん'),
          frequencyRank: 152,
          dictionaryId: dictionaryId,
        ),
      ]);
      await seedDb.close();
      final freshIndexes = indexes();

      // The indexes as schema 28 had them.
      final legacyDb = sqlite.sqlite3.open(dbFile.path);
      for (final sql in [
        'DROP INDEX idx_freq_expr_rank',
        'DROP INDEX idx_freq_read_rank',
        'DROP INDEX idx_freq_very_common',
        'CREATE INDEX idx_expression ON dictionary_entries (expression)',
        'CREATE INDEX idx_reading ON dictionary_entries (reading)',
        'CREATE INDEX idx_freq_expression ON frequencies (expression)',
        'CREATE INDEX idx_freq_reading ON frequencies (reading)',
        'CREATE INDEX idx_freq_expr_read ON frequencies (expression, reading)',
        'PRAGMA user_version = 28',
      ]) {
        legacyDb.execute(sql);
      }
      legacyDb.close();

      final migratedDb = AppDatabase(NativeDatabase(dbFile));
      addTearDown(migratedDb.close);
      final results = await DictionaryQueryService(
        migratedDb,
      ).fuzzySearchWithSource('じか');
      expect(results.single.entry.expression, '時間');
      expect(results.single.frequencyRank, 152);

      expect(indexes(), freshIndexes);
      expect(freshIndexes.keys.toSet(), {
        'idx_expr_dictid',
        'idx_read_dictid',
        'idx_freq_expr_rank',
        'idx_freq_read_rank',
        'idx_freq_very_common',
      });
    },
  );
}
