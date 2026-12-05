import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/library/presentation/providers/library_providers.dart';
import 'package:mekuru/features/manga/data/services/mokuro_parser.dart';
import 'package:mekuru/l10n/generated/app_localizations_en.dart';
import 'package:mekuru/main.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart' show PdfException, PdfPasswordException;
import 'package:rar_reader/rar_reader.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sqlite3/sqlite3.dart' show SqliteException;
// ignore: depend_on_referenced_packages
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import '../../../../shared/epub_fixtures.dart';
import '../../../../shared/fake_path_provider.dart';
import '../../../../shared/rar_fixtures.dart';
import '../../../../shared/test_database.dart';
import '../../../../test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final en = AppLocalizationsEn();
  late Directory tempDir;
  late AppDatabase db;
  late ProviderContainer container;
  final fixtureDirs = <String>[];

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('book_import_test_');
    PathProviderPlatform.instance = FakePathProviderPlatform(tempDir.path);
    db = createTestDatabase();
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() async {
    // Cancel the success banner auto-dismiss timer before disposal.
    container.read(bookImportProvider.notifier).clearState();
    container.dispose();
    await db.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
    for (final dir in fixtureDirs) {
      try {
        Directory(dir).deleteSync(recursive: true);
      } catch (_) {
        // Windows can hold locks on temp files; OS cleans them up.
      }
    }
    fixtureDirs.clear();
  });

  Future<String> fixtureEpub({
    required String title,
    required String fileName,
  }) async {
    final path = await createTestEpub(title: title, fileName: fileName);
    fixtureDirs.add(File(path).parent.path);
    return path;
  }

  group('BookImportNotifier.importFiles', () {
    test('imports multiple EPUBs and reports a batch summary', () async {
      final paths = [
        await fixtureEpub(title: '坊っちゃん', fileName: 'botchan.epub'),
        await fixtureEpub(title: '走れメロス', fileName: 'melos.epub'),
      ];

      final states = <BookImportState>[];
      container.listen(bookImportProvider, (_, next) => states.add(next));

      final imported = await container
          .read(bookImportProvider.notifier)
          .importFiles(paths, format: 'epub');

      expect(imported, 2);

      final books = await db.select(db.books).get();
      expect(books, hasLength(2));
      expect(books.map((b) => b.title), containsAll(['坊っちゃん', '走れメロス']));

      final finalState = container.read(bookImportProvider);
      expect(finalState.isImporting, isFalse);
      expect(finalState.successMessage!(en), 'Imported 2 books');

      final batchSteps = states
          .where((s) => s.batchTotal != null)
          .map((s) => (s.batchCurrent, s.batchTotal))
          .toSet();
      expect(batchSteps, containsAll([(1, 2), (2, 2)]));
    });

    test('continues past a failing file and summarizes the failure', () async {
      final good = await fixtureEpub(title: '坊っちゃん', fileName: 'good.epub');
      final missing = '${tempDir.path}/missing.epub'; // never written

      final imported = await container
          .read(bookImportProvider.notifier)
          .importFiles([missing, good], format: 'epub');

      expect(imported, 1);

      final books = await db.select(db.books).get();
      expect(books, hasLength(1));
      expect(books.single.title, '坊っちゃん');

      final state = container.read(bookImportProvider);
      expect(state.isImporting, isFalse);
      expect(
        state.error!(en),
        'Imported 1 of 2.\n'
        "Couldn't import missing.epub: The file couldn't be read.",
      );
    });

    test('a single failed file says why, without a batch summary', () async {
      final empty = File('${tempDir.path}/empty.cbz')
        ..writeAsBytesSync(const []);

      await container.read(bookImportProvider.notifier).importFiles([
        empty.path,
      ], format: 'cbz');

      expect(
        container.read(bookImportProvider).error!(en),
        "Couldn't import empty.cbz: No pages or images were found.",
      );
    });

    test(
      'single file keeps the per-book success message and Open Now book',
      () async {
        final path = await fixtureEpub(title: '吾輩は猫である', fileName: 'neko.epub');

        final imported = await container
            .read(bookImportProvider.notifier)
            .importFiles([path], format: 'epub');

        expect(imported, 1);

        final state = container.read(bookImportProvider);
        expect(state.successMessage!(en), '"吾輩は猫である" added to library!');
        expect(state.importedBook, isNotNull);
        expect(state.batchTotal, isNull);
      },
    );

    test('importOne records the source on the book it returns', () async {
      // The free-book Read action and the scanned-PDF notice hold this
      // book; OCR reads its source to pick the NDL model.
      final path = await fixtureEpub(title: '走れメロス', fileName: 'free.epub');

      final book = await container
          .read(bookImportProvider.notifier)
          .importOne(path, format: 'epub', sourceId: 'aozora:1567');

      expect(book.sourceId, 'aozora:1567');
      expect((await db.select(db.books).getSingle()).sourceId, 'aozora:1567');
    });

    test('imports several mokuro volumes from one folder', () async {
      final folder = p.join(tempDir.path, 'mokuro_out');
      Directory(folder).createSync();
      String volume(String stem) {
        // mokuro writes <stem>.mokuro beside a <stem>/ folder of pages.
        File(p.join(folder, stem, '0001.png'))
          ..createSync(recursive: true)
          ..writeAsBytesSync(img.encodePng(img.Image(width: 8, height: 8)));
        return (File(p.join(folder, '$stem.mokuro'))..writeAsStringSync(
              jsonEncode({
                'version': '0.2.1',
                'title': stem,
                'volume': stem,
                'pages': [
                  {
                    'img_path': '0001.png',
                    'img_width': 8,
                    'img_height': 8,
                    'blocks': [],
                  },
                ],
              }),
            ))
            .path;
      }

      final broken = File(p.join(folder, 'broken.mokuro'))
        ..writeAsStringSync('{');
      final notifier = container.read(bookImportProvider.notifier);

      expect(
        await notifier.importFiles([
          volume('vol1'),
          volume('vol2'),
        ], format: 'manga'),
        2,
      );
      expect(
        container.read(bookImportProvider).successMessage!(en),
        'Imported 2 books',
      );
      expect(
        (await db.select(db.books).get()).map((b) => b.title),
        unorderedEquals(['vol1', 'vol2']),
      );

      expect(
        await notifier.importFiles([
          volume('vol3'),
          broken.path,
        ], format: 'manga'),
        1,
      );
      expect(
        container.read(bookImportProvider).error!(en),
        startsWith("Imported 1 of 2.\nCouldn't import broken.mokuro:"),
      );
    });

    test('a RAR says why it could not be imported', skip: rarSkip, () async {
      final encrypted = File(p.join(tempDir.path, 'locked.cbr'))
        ..writeAsBytesSync(rar4EncryptedHeaders);
      final solid = File(p.join(tempDir.path, 'old.cbr'))
        ..writeAsBytesSync(markRar4Solid(rar4Basic));

      await container.read(bookImportProvider.notifier).importFiles([
        encrypted.path,
        solid.path,
      ], format: 'cbz');

      expect(
        container.read(bookImportProvider).error!(en),
        'Imported 0 of 2.\n'
        "Couldn't import locked.cbr: ${en.libraryImportReasonPasswordProtected}\n"
        "Couldn't import old.cbr: ${en.libraryImportReasonSolidRar}",
      );
      expect(await db.select(db.books).get(), isEmpty);
    });

    test('returns 0 for an empty path list without touching state', () async {
      final imported = await container
          .read(bookImportProvider.notifier)
          .importFiles(const [], format: 'epub');

      expect(imported, 0);
      expect(container.read(bookImportProvider).isImporting, isFalse);
    });
  });

  test('importFailureReason names each kind of failure', () {
    String reason(Object error) => importFailureReason(en, error);

    expect(
      reason(const PdfPasswordException('No password supplied')),
      en.libraryImportReasonPasswordProtected,
    );
    expect(
      reason(const RarEncryptedException('b.jpg is encrypted')),
      en.libraryImportReasonPasswordProtected,
    );
    expect(
      reason(const RarSolidUnsupportedException('Solid RAR 4 archive')),
      en.libraryImportReasonSolidRar,
    );
    expect(
      reason(const RarException('Truncated RAR file data')),
      en.libraryImportReasonDamaged,
    );
    expect(
      reason(const PdfException('Failed to load PDF document', 3)),
      en.libraryImportReasonDamaged,
    );
    expect(
      reason(const PdfException('Failed to load PDF document', 2)),
      en.libraryImportReasonUnreadable,
    );
    expect(
      reason(const FormatException('EPUB file is corrupt')),
      en.libraryImportReasonDamaged,
    );
    expect(reason(const NoPagesException()), en.libraryImportReasonNoPages);
    expect(
      reason(const MangaImagesMissingException('Vol 1')),
      en.libraryImportReasonImagesMissing(folder: 'Vol 1'),
    );
    expect(
      reason(UnsupportedError('Unsupported file type: .txt')),
      en.libraryImportReasonUnsupported,
    );
    expect(
      reason(const PathNotFoundException('a.epub', OSError('No such file', 2))),
      en.libraryImportReasonUnreadable,
    );
    expect(
      reason(const FileSystemException('write', 'a', OSError('Full', 28))),
      en.localOcrStorageFull,
    );
    expect(reason(StateError('bug')), en.libraryImportReasonUnknown);
  });

  test('an import that fills the database says storage is full', () {
    expect(
      importFailureReason(
        en,
        SqliteException(
          extendedResultCode: 13,
          message: 'database or disk is full',
        ),
      ),
      en.localOcrStorageFull,
    );
  });

  group('BookImportNotifier failure telemetry', () {
    late List<({String message, Map<String, SentryAttribute> attrs, bool warn})>
    logs;
    late List<({String name, Map<String, SentryAttribute>? attrs})> counts;

    setUp(() {
      logs = [];
      counts = [];
      usageLogSinkOverride = (message, attributes, {required isWarning}) =>
          logs.add((message: message, attrs: attributes, warn: isWarning));
      usageCountSinkOverride = (name, value, attributes) =>
          counts.add((name: name, attrs: attributes));
      usageAnalyticsSinkOverride = (name, parameters) {};
    });

    tearDown(() {
      usageLogSinkOverride = null;
      usageCountSinkOverride = null;
      usageAnalyticsSinkOverride = null;
    });

    test('reports a failed import as a warning, and counts it', () async {
      final missing = '${tempDir.path}/missing.epub'; // never written

      await container.read(bookImportProvider.notifier).importFiles([
        missing,
      ], format: 'epub');

      final failures = logs.where((l) => l.message == 'book.import_failed');
      expect(failures, hasLength(1));
      expect(failures.single.warn, isTrue);
      expect(failures.single.attrs['format']?.value, 'epub');
      // The exception text can embed the book file name, so only its type
      // may leave the device.
      expect(failures.single.attrs, contains('error_type'));
      expect(failures.single.attrs.containsKey('missing.epub'), isFalse);

      // Counting as well as logging is what makes a failure *rate* derivable
      // against book.imported.
      final counted = counts.where((c) => c.name == 'book.import_failed');
      expect(counted, hasLength(1));
      expect(counted.single.attrs?['format']?.value, 'epub');
    });

    test('logs nothing on the failure channel when imports succeed', () async {
      final path = await fixtureEpub(title: '坊っちゃん', fileName: 'ok.epub');

      await container.read(bookImportProvider.notifier).importFiles([
        path,
      ], format: 'epub');

      expect(logs.where((l) => l.warn), isEmpty);
      expect(counts.where((c) => c.name == 'book.import_failed'), isEmpty);
    });
  });
  group('the no-OCR hint after a CBZ import', () {
    Future<String> cbz(String name, {required bool withMokuro}) async {
      final page = img.encodePng(img.Image(width: 8, height: 8));
      final archive = Archive()
        ..addFile(ArchiveFile('p1.png', page.length, page));
      if (withMokuro) {
        // What Mekuru's own CBZ export embeds for a book with OCR.
        final mokuro = utf8.encode(
          jsonEncode({
            'pages': [
              {
                'img_path': 'p1.png',
                'img_width': 8,
                'img_height': 8,
                'blocks': const [],
              },
            ],
          }),
        );
        archive.addFile(ArchiveFile('$name.mokuro', mokuro.length, mokuro));
      }
      final path = p.join(tempDir.path, '$name.cbz');
      await File(path).writeAsBytes(ZipEncoder().encode(archive));
      return path;
    }

    for (final withMokuro in [false, true]) {
      testWidgets(
        withMokuro
            ? 'is not shown for a CBZ that brought its OCR along'
            : 'is shown for a CBZ without OCR data',
        (tester) async {
          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: buildLocalizedTestApp(
                scaffoldMessengerKey: scaffoldMessengerKey,
                home: const Scaffold(),
              ),
            ),
          );
          await tester.runAsync(() async {
            final path = await cbz('volume', withMokuro: withMokuro);
            await container.read(bookImportProvider.notifier).importFiles([
              path,
            ], format: 'cbz');
          });
          await tester.pump();

          expect(
            find.text(en.libraryImportedWithoutOcrMessage),
            withMokuro ? findsNothing : findsOneWidget,
          );
        },
      );
    }
  });
}
