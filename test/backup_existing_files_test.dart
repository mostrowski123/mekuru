import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/backup/data/models/backup_manifest.dart';
import 'package:mekuru/features/backup/data/repositories/pending_book_data_repository.dart';
import 'package:mekuru/features/backup/data/services/backup_serializer.dart';
import 'package:mekuru/features/backup/data/services/backup_service.dart';
import 'package:mekuru/features/backup/data/services/book_match_service.dart';
import 'package:mekuru/features/backup/data/services/restore_service.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/library/presentation/providers/library_providers.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/data/services/manga_lookup_override_storage.dart';
import 'package:mekuru/main.dart' show databaseProvider;
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

import 'shared/epub_fixtures.dart';
import 'shared/fake_path_provider.dart';
import 'shared/test_database.dart';

/// A reading data backup written by Mekuru 1.83.1, of a CBZ and an EPUB read
/// halfway with one bookmark each. Never regenerate it: files like this one
/// are on people's phones and must keep restoring. Its manga key hashed the
/// page data too, so no import can produce that key again.
const _backupFrom1831 =
    '{"version":1,"appName":"mekuru","createdAt":"2026-12-24T10:31:45.577024Z",'
    '"settings":{"app":{"app.theme_mode":"dark"},"reader":{}},'
    '"dictionaryPreferences":[],"savedWords":[],"books":['
    '{"bookKey":"manga::sha256::19d1f8cafb01bc4f06f568ec8050e7c39d57bbb9ccbddf806fe8b9c2f9240e71",'
    '"title":"Vol 1","bookType":"manga","language":null,'
    '"pageProgressionDirection":null,"primaryWritingMode":null,'
    '"lastReadCfi":"1","readProgress":0.5,"lastReadAt":"2026-12-01T00:00:00.000Z",'
    '"overrideVerticalText":null,"overrideReadingDirection":null,'
    '"furiganaMode":null,"mangaSpreadShift":null,"favorite":false,"collections":[],'
    '"bookmarks":[{"cfi":"1","progress":0.0,"chapterTitle":"","userNote":"note",'
    '"dateAdded":"2026-12-01T00:00:00.000Z"}],"highlights":[]},'
    '{"bookKey":"epub::sha256::a68b17bfa4e75861e8989887f4f49d1946b7dee210faffd2ca35b61c284c775f",'
    '"title":"Old EPUB","bookType":"epub","language":null,'
    '"pageProgressionDirection":null,"primaryWritingMode":null,'
    '"lastReadCfi":"1","readProgress":0.5,"lastReadAt":"2026-12-01T00:00:00.000Z",'
    '"overrideVerticalText":null,"overrideReadingDirection":null,'
    '"furiganaMode":null,"mangaSpreadShift":null,"favorite":false,"collections":[],'
    '"bookmarks":[{"cfi":"1","progress":0.0,"chapterTitle":"","userNote":"note",'
    '"dateAdded":"2026-12-01T00:00:00.000Z"}],"highlights":[]}],'
    '"collections":[],"favoriteCollections":[],"readingSessions":[],'
    '"wordEvents":[],"serverConnections":[],"userDefinitions":[]}';

/// Reading data that goes out in a `.mekuru` file and comes back once the
/// same files are imported again, on this device or another.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;
  final opened = <AppDatabase>[];

  setUp(() {
    tmp = Directory.systemTemp.createTempSync('backup_existing_files_');
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    for (final db in opened) {
      await db.close();
    }
    opened.clear();
    try {
      tmp.deleteSync(recursive: true);
    } on FileSystemException {
      // Windows can hold locks on freshly written files.
    }
  });

  /// A device of its own: an empty library and its own app folder.
  AppDatabase newDevice() {
    final dir = Directory(p.join(tmp.path, 'device_${opened.length}'))
      ..createSync();
    useFakePathProvider(dir.path);
    final db = createTestDatabase();
    opened.add(db);
    return db;
  }

  /// A CBZ of two pages titled "Vol 1"; [seed] makes them another manga's.
  /// One file per seed: a zip made again has another time in it.
  Future<Book> importManga(AppDatabase db, {int seed = 0}) async {
    final file = File(p.join(tmp.path, 'src_$seed', 'Vol 1.cbz'));
    if (!file.existsSync()) {
      final archive = Archive();
      for (final page in ['001.png', '002.png']) {
        final bytes = [137, 80, 78, 71, page.codeUnitAt(2), seed];
        archive.addFile(ArchiveFile(page, bytes.length, bytes));
      }
      file
        ..createSync(recursive: true)
        ..writeAsBytesSync(ZipEncoder().encode(archive));
    }
    return (await BookRepository(db).importCbz(file.path)).book;
  }

  Future<void> read(AppDatabase db, Book book, double progress) =>
      (db.update(db.books)..where((t) => t.id.equals(book.id))).write(
        BooksCompanion(
          readProgress: Value(progress),
          lastReadCfi: const Value('1'),
        ),
      );

  Future<BackupManifest> backUp(AppDatabase db) async =>
      BackupSerializer.decode(
        BackupSerializer.encode(
          await BackupService(db, BookMatchService()).createBackup(),
        ),
      );

  RestoreService restoreService(AppDatabase db) =>
      RestoreService(db, BookMatchService(), PendingBookDataRepository(db));

  Future<RestoreBookResult> restore(AppDatabase db, BackupManifest manifest) =>
      restoreService(db).restoreBooks(manifest);

  /// What every import does once the book is in the library.
  Future<Book> afterImport(AppDatabase db, Book book) async {
    final container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
    addTearDown(container.dispose);
    await container
        .read(bookImportProvider.notifier)
        .applyPendingBackupData(book);
    return (await BookRepository(db).getBookById(book.id))!;
  }

  group('a backup from Mekuru 1.83.1', () {
    final manifest = BackupSerializer.decode(_backupFrom1831);

    test('gives back progress when the files are imported after it', () async {
      final db = newDevice();
      expect((await restore(db, manifest)).pending, 2);

      final manga = await afterImport(db, await importManga(db));
      final epub = await afterImport(
        db,
        await BookRepository(
          db,
        ).importEpub(await createTestEpub(title: 'Old EPUB')),
      );

      expect(manga.readProgress, 0.5);
      expect(epub.readProgress, 0.5);
      expect(await db.select(db.bookmarks).get(), hasLength(2));
      expect(await db.select(db.pendingBookDatas).get(), isEmpty);
    });

    test('finds a manga that is already in the library', () async {
      final db = newDevice();
      final book = await importManga(db);
      // 1.83.1 left the manga's data waiting for good.
      await PendingBookDataRepository(db).replace(
        manifest.books.first.bookKey,
        [BackupSerializer.encodeBookEntry(manifest.books.first)],
      );
      expect((await restore(db, manifest)).applied, 1);
      expect(
        (await BookRepository(db).getBookById(book.id))!.readProgress,
        0.5,
      );
      final waiting = await db.select(db.pendingBookDatas).get();
      expect(waiting.map((row) => row.bookKey), [manifest.books.last.bookKey]);
    });

    test('does not guess between two manga with its title', () async {
      final db = newDevice();
      await importManga(db, seed: 1);
      await importManga(db, seed: 2);
      final result = await restore(db, manifest);
      expect(result.applied, 0);
      expect(result.pending, 2);
    });

    test(
      'tells two manga of one title apart where its key still fits',
      () async {
        // The same device, and page data nobody rewrote since the backup.
        final db = newDevice();
        final match = BookMatchService();
        final entries = <BackupBookEntry>[];
        for (final seed in [1, 2]) {
          final book = await importManga(db, seed: seed);
          entries.add(
            BackupBookEntry(
              bookKey:
                  'manga::sha256::'
                  '${await match.computeSha256ForPath(book.filePath)}',
              title: 'Vol 1',
              bookType: 'manga',
              readProgress: seed / 10,
              bookmarks: const [],
              highlights: const [],
            ),
          );
        }
        final result = await restore(
          db,
          BackupManifest(
            version: 1,
            createdAt: DateTime.utc(2026),
            settings: const BackupSettings(app: {}, reader: {}),
            savedWords: const [],
            books: entries,
          ),
        );
        expect(result.applied, 2);
        expect((await db.select(db.books).get()).map((b) => b.readProgress), [
          0.1,
          0.2,
        ]);
      },
    );
  });

  test('manga of one title each get their own progress back', () async {
    final source = newDevice();
    await read(source, await importManga(source, seed: 1), 0.3);
    await read(source, await importManga(source, seed: 2), 0.7);
    final manifest = await backUp(source);

    final target = newDevice();
    expect((await restore(target, manifest)).pending, 2);
    final second = await afterImport(
      target,
      await importManga(target, seed: 2),
    );
    final first = await afterImport(target, await importManga(target, seed: 1));
    expect(first.readProgress, 0.3);
    expect(second.readProgress, 0.7);
  });

  test('a manga keeps its key when its page data is rewritten', () async {
    final db = newDevice();
    final book = await importManga(db);
    await read(db, book, 0.3);
    final before = (await backUp(db)).books.single.bookKey;

    final cache = File(p.join(book.filePath, mangaPagesCacheFileName));
    final decoded = jsonDecode(cache.readAsStringSync()) as Map;
    cache.writeAsStringSync(jsonEncode({...decoded, 'autoCropVersion': 8}));

    expect((await backUp(db)).books.single.bookKey, before);
  });

  test('data still waiting for its book goes into the next backup', () async {
    final first = newDevice();
    await restore(first, BackupSerializer.decode(_backupFrom1831));
    final manifest = await backUp(first);
    expect(manifest.books.map((b) => b.title), ['Vol 1', 'Old EPUB']);

    final second = newDevice();
    await restore(second, manifest);
    final manga = await afterImport(second, await importManga(second));
    expect(manga.readProgress, 0.5);
  });

  test('two copies of one manga each keep their own data', () async {
    final source = newDevice();
    for (final progress in [0.3, 0.7]) {
      await read(source, await importManga(source), progress);
    }
    final manifest = await backUp(source);

    // On the same device: a conflict each, none for the other's book.
    final conflicts = (await restore(source, manifest)).conflicts;
    expect(conflicts.map((c) => c.existingBook.id).toSet(), hasLength(2));
    for (final conflict in conflicts) {
      expect(
        conflict.backupEntry.readProgress,
        conflict.existingBook.readProgress,
      );
    }

    // On another, restored twice, with a backup made in between imports.
    var target = newDevice();
    await restore(target, manifest);
    await restore(target, manifest);
    await afterImport(target, await importManga(target));
    final between = await backUp(target);
    expect(between.books.map((b) => b.readProgress).toSet(), {0.3, 0.7});
    await afterImport(target, await importManga(target));
    final books = await target.select(target.books).get();
    expect(books.map((b) => b.readProgress).toSet(), {0.3, 0.7});
    expect(await target.select(target.pendingBookDatas).get(), isEmpty);
  });

  test('linked manga of one title keep a key each', () async {
    // Their pages stay outside Mekuru: only the page data is in the library.
    final db = newDevice();
    for (final (dir, progress) in [('a', 0.3), ('b', 0.7)]) {
      final folder = Directory(p.join(tmp.path, 'linked_$dir'))..createSync();
      File(
        p.join(folder.path, mangaPagesCacheFileName),
      ).writeAsStringSync('{"imageDirPath":"/$dir"}');
      await db
          .into(db.books)
          .insert(
            BooksCompanion.insert(
              title: 'Vol 1',
              filePath: folder.path,
              bookType: const Value('manga'),
              readProgress: Value(progress),
            ),
          );
    }
    final manifest = await backUp(db);
    expect(manifest.books.map((b) => b.bookKey).toSet(), hasLength(2));
    for (final conflict in (await restore(db, manifest)).conflicts) {
      expect(
        conflict.backupEntry.readProgress,
        conflict.existingBook.readProgress,
      );
    }
  });

  test('waiting data that cannot be read costs nothing else', () async {
    final db = newDevice();
    await restore(db, BackupSerializer.decode(_backupFrom1831));
    await PendingBookDataRepository(
      db,
    ).replace('manga::sha256::broken', ['{"tit']);
    expect((await backUp(db)).books, hasLength(2));
    expect((await afterImport(db, await importManga(db))).readProgress, 0.5);
  });

  test('a new backup tells manga of one title apart by their file', () async {
    final source = newDevice();
    await read(source, await importManga(source, seed: 1), 0.3);
    final manifest = await backUp(source);

    // Another manga of that title takes nothing, waiting or in the library.
    final target = newDevice();
    final other = await importManga(target, seed: 2);
    expect((await restore(target, manifest)).pending, 1);
    expect((await afterImport(target, other)).readProgress, 0);

    // The same file does, though its pages came out differently this time.
    final same = await importManga(target, seed: 1);
    final page = Directory(same.filePath)
        .listSync(recursive: true)
        .whereType<File>()
        .firstWhere((file) => file.path.endsWith('001.png'));
    page.writeAsBytesSync([...page.readAsBytesSync(), 0]);
    expect((await afterImport(target, same)).readProgress, 0.3);
    await (target.update(target.books)).write(
      const BooksCompanion(readProgress: Value(0), lastReadCfi: Value(null)),
    );
    expect((await restore(target, manifest)).applied, 1);
    expect(
      (await BookRepository(target).getBookById(same.id))!.readProgress,
      0.3,
    );
  });

  test('overwriting a book drops the place kept for its server', () async {
    final db = newDevice();
    final id = await db
        .into(db.books)
        .insert(
          BooksCompanion.insert(
            title: 'T',
            filePath: '/none',
            readProgress: const Value(0.9),
            lastReadHref: const Value('ch9.xhtml'),
            lastReadProgression: const Value(0.8),
          ),
        );
    await restoreService(db).applyBookData(
      id,
      const BackupBookEntry(
        bookKey: 'epub::t',
        title: 'T',
        bookType: 'epub',
        readProgress: 0.3,
        bookmarks: [],
        highlights: [],
      ),
    );
    final book = (await BookRepository(db).getBookById(id))!;
    expect((book.lastReadHref, book.lastReadProgression), (null, null));
  });

  group('manga lookup corrections', () {
    final storage = MangaLookupOverrideStorage();
    Future<void> correct(int bookId, String word, String term) =>
        storage.saveOverride(
          bookId: bookId,
          surfaceForm: word,
          dictionaryForm: word,
          lookupTerm: term,
        );
    Future<String?> correction(int bookId, String word) => storage.loadOverride(
      bookId: bookId,
      surfaceForm: word,
      dictionaryForm: word,
    );
    Future<void> restoreAll(AppDatabase db, BackupManifest manifest) async {
      final service = restoreService(db);
      expect(await service.restoreSettings(manifest), isTrue);
      await service.restoreBooks(manifest);
    }

    test('follow their book to a device where it has another id', () async {
      final source = newDevice();
      final book = await importManga(source, seed: 1);
      await correct(book.id, 'a', 'from the backup');
      final manifest = await backUp(source);

      SharedPreferences.setMockInitialValues({});
      final target = newDevice();
      final other = await importManga(target, seed: 2);
      expect(other.id, book.id);
      await correct(other.id, 'b', 'made here');
      await restoreAll(target, manifest);
      final again = await afterImport(
        target,
        await importManga(target, seed: 1),
      );

      expect(
        manifest.settings.app,
        isNot(contains(MangaLookupOverrideStorage.prefsKey)),
      );
      expect(await correction(again.id, 'a'), 'from the backup');
      expect(await correction(other.id, 'a'), isNull);
      expect(await correction(other.id, 'b'), 'made here');
    });

    test('of an older backup add to those made here', () async {
      // Up to 1.83.1 the file filed them under the ids of its device.
      final db = newDevice();
      final book = await importManga(db);
      await correct(book.id, 'both', 'made here');
      final old = jsonDecode(_backupFrom1831) as Map<String, dynamic>;
      ((old['settings'] as Map)['app']
          as Map)[MangaLookupOverrideStorage.prefsKey] = jsonEncode({
        '${book.id}': {
          jsonEncode(['a', 'a']): 'from the backup',
          jsonEncode(['both', 'both']): 'from the backup',
        },
      });
      await restoreAll(db, BackupSerializer.decode(jsonEncode(old)));

      expect(await correction(book.id, 'a'), 'from the backup');
      expect(await correction(book.id, 'both'), 'made here');
    });
  });
}
