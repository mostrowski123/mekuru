import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:integration_test/integration_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/library/presentation/providers/library_providers.dart';
import 'package:mekuru/features/library/presentation/screens/library_screen.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/data/services/manga_cache_store.dart';
import 'package:mekuru/features/manga/presentation/screens/manga_reader_screen.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/main.dart' show navigatorKey;
import 'package:path/path.dart' as p;

import 'shared/pdf_fixtures.dart';
import 'shared/test_infrastructure.dart';
import 'test_helpers.dart';

/// PDF import on device: PDFium renders the pages and reads the text layer
/// of the generated fixtures (tools/make_pdf_fixtures.py), the glyphs become
/// tappable blocks, scanned PDFs explain themselves, and PDF books turn
/// their own way, as other manga do when their file declares a direction.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('pdf_import_');
    await cleanupAppBooksDir();
  });

  tearDown(() async {
    if (await tempDir.exists()) await tempDir.delete(recursive: true);
    await cleanupAppBooksDir();
  });

  Future<String> writeFixture(String name, String base64) async {
    final path = p.join(tempDir.path, name);
    await File(path).writeAsBytes(base64Decode(base64));
    return path;
  }

  Future<MokuroBook> pagesOf(Book book) =>
      MangaCacheStore.read(p.join(book.filePath, mangaPagesCacheFileName));

  String textOf(MokuroPage page) =>
      page.blocks.map((block) => block.lines.join()).join();

  Future<void> openReader(
    WidgetTester tester,
    AppDatabase db,
    Book book,
  ) async {
    // The global manga direction is left to right.
    final settings = InMemoryReaderSettingsStorage();
    await settings.save(
      const ReaderSettings(mangaReadingDirection: ReaderDirection.ltr),
    );
    await tester.pumpWidget(
      buildIntegrationTestApp(
        db: db,
        home: MangaReaderScreen(book: book),
        readerSettingsStorage: settings,
      ),
    );
    await pumpUntilVisible(tester, find.byType(PageView));
    await tester.pump(const Duration(milliseconds: 500));
  }

  bool readsRightToLeft(WidgetTester tester) =>
      tester.widget<PageView>(find.byType(PageView)).reverse;

  testWidgets('a text PDF imports as pages with tappable Japanese words', (
    tester,
  ) async {
    final db = createTestDatabase();
    addTearDown(db.close);

    final path = await writeFixture('graded_reader.pdf', textPdfBase64);
    final pdf = await BookRepository(db).importPdf(path);

    expect(pdf.scanned, isFalse);
    expect(pdf.book.title, 'graded_reader');
    expect(pdf.book.bookType, 'manga');
    expect(pdf.book.totalPages, 2);
    // One vertical page of two: a tie turns right to left.
    expect(pdf.book.pageProgressionDirection, 'rtl');
    expect(File(path).existsSync(), isTrue, reason: 'caller keeps the PDF');

    final manga = await pagesOf(pdf.book);
    expect(manga.fromPdf, isTrue);
    expect(manga.ocrSource, 'pdf');
    expect(manga.ocrCompleted, isTrue);
    final [horizontal, vertical] = manga.pages;
    // As wide as an 11-inch iPad's screen, or the page is blown up and blurry.
    expect(horizontal.imgWidth, greaterThanOrEqualTo(1668));
    expect(horizontal.blocks.every((block) => !block.vertical), isTrue);
    expect(vertical.blocks.every((block) => block.vertical), isTrue);
    for (final page in manga.pages) {
      expect(textOf(page), contains('今日は学校で日本語を勉強します。'));
      // Furigana is drawn beside the text, never looked up.
      expect(textOf(page), isNot(contains('きょう')));
      expect(page.blocks.expand((block) => block.words), isNotEmpty);
      // The reader draws text pages from the PDF: only the cover is a file.
      expect(page.drawn, isTrue);
      expect(
        File(p.join(manga.imageDirPath, page.imageFileName)).existsSync(),
        page == horizontal,
      );
    }
    expect(File(manga.pdfPath).existsSync(), isTrue);
  });

  testWidgets(
    'a text page has a pixel for each of the screen, also zoomed in',
    (tester) async {
      final db = createTestDatabase();
      addTearDown(db.close);
      final path = await writeFixture('graded_reader.pdf', textPdfBase64);
      final book = (await BookRepository(db).importPdf(path)).book;
      await openReader(tester, db, book);

      // The page on screen, then what is drawn over it while zoomed in.
      final viewer = find.byType(InteractiveViewer).hitTestable();
      List<Size> shown() => [
        for (final raw in tester.widgetList<RawImage>(
          find.descendant(of: viewer, matching: find.byType(RawImage)),
        ))
          if (raw.image case final image?)
            Size(image.width.toDouble(), image.height.toDouble()),
      ];
      Future<void> pumpUntilShown(int count) async {
        for (var i = 0; i < 100 && shown().length != count; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
        expect(shown(), hasLength(count));
      }

      await pumpUntilShown(1);
      final screen = tester.view.physicalSize;
      final fitted = applyBoxFit(
        BoxFit.contain,
        const Size(420, 595),
        screen,
      ).destination;
      expect(shown().single.width, closeTo(fitted.width, 3));
      expect(shown().single.height, closeTo(fitted.height, 3));

      final transform = tester
          .widget<InteractiveViewer>(viewer)
          .transformationController!;
      final center = tester.getCenter(viewer);
      transform.value = Matrix4.identity()
        ..translateByDouble(-center.dx * 2, -center.dy * 2, 0, 1)
        ..scaleByDouble(3, 3, 1, 1);
      await pumpUntilShown(2);
      // Three times the page is more than the screen: what is on it, no more.
      expect(shown().last.width, closeTo(screen.width, 3));
      expect(
        shown().last.height,
        closeTo(math.min(fitted.height * 3, screen.height), 3),
      );

      transform.value = Matrix4.identity();
      await pumpUntilShown(1);
    },
  );

  testWidgets("a PDF's outline becomes the reader's contents list", (
    tester,
  ) async {
    final l10n = await loadExpectedL10n();
    final db = createTestDatabase();
    addTearDown(db.close);
    final path = await writeFixture('manual.pdf', contentsPdfBase64);
    final book = (await BookRepository(db).importPdf(path)).book;

    expect(
      [
        for (final entry in (await pagesOf(book)).contents)
          (entry.title, entry.pageIndex, entry.depth),
      ],
      [('第一章', 0, 0), ('はじめに', 1, 1), ('第二章', 2, 0)],
    );

    await openReader(tester, db, book);
    await tester.tapAt(tester.getCenter(find.byType(MangaReaderScreen)));
    await pumpUntilVisible(tester, find.byIcon(Icons.list));
    await tester.tap(find.byTooltip(l10n.readerTableOfContents));
    await pumpUntilVisible(tester, find.text('第二章'));
    await tester.pump(const Duration(milliseconds: 500)); // the sheet's slide
    await tester.tap(find.text('第二章'));
    await pumpUntilGone(tester, find.text('第二章'));

    expect(
      tester.widget<PageView>(find.byType(PageView)).controller!.page,
      2.0,
    );
  });

  testWidgets('PDFs added together import one after another', (tester) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final repo = BookRepository(db);
    final path = await writeFixture('graded_reader.pdf', textPdfBase64);
    final progress = <String>[];

    final imports = [
      for (final title in ['first', 'second'])
        repo.importPdf(
          path,
          title: title,
          onProgress: (_) => progress.add(title),
        ),
    ];
    expect(BookRepository.hasImportInFlight, isTrue);
    await Future.wait(imports);

    expect(progress, ['first', 'first', 'second', 'second']);
    expect(BookRepository.hasImportInFlight, isFalse);
  });

  testWidgets('a scanned PDF tells the user why its words are not tappable', (
    tester,
  ) async {
    final l10n = await loadExpectedL10n();
    final db = createTestDatabase();
    addTearDown(db.close);
    final path = await writeFixture('scan.pdf', scannedPdfBase64);

    await tester.pumpWidget(
      buildIntegrationTestApp(
        db: db,
        home: const LibraryScreen(),
        navigatorKey: navigatorKey,
      ),
    );
    await tester.pumpAndSettle();
    final container = ProviderScope.containerOf(
      tester.element(find.byType(LibraryScreen)),
    );

    final imported = await container
        .read(bookImportProvider.notifier)
        .importFiles([path], format: 'pdf');
    expect(imported, 1);

    await pumpUntilVisible(tester, find.text(l10n.pdfScannedTitle));
    expect(find.text(l10n.ocrRunActionTitle), findsOneWidget);
    await tester.tap(find.text(l10n.commonOk));
    await pumpUntilGone(tester, find.text(l10n.pdfScannedTitle));

    final book = (await db.select(db.books).get()).single;
    // Nothing tells the direction: it follows the reader's setting.
    expect(book.pageProgressionDirection, isNull);
    final manga = await pagesOf(book);
    expect(manga.fromPdf, isTrue);
    expect(manga.ocrCompleted, isFalse, reason: 'OCR can still fill it');
    expect(manga.pages.expand((page) => page.blocks), isEmpty);

    container.read(bookImportProvider.notifier).clearState();
    await tester.pump();
  });

  testWidgets('a phrase-spaced line that starts beyond the BMP reads right', (
    tester,
  ) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final path = await writeFixture('phrases.pdf', phrasePdfBase64);

    final book = (await BookRepository(db).importPdf(path)).book;
    final page = (await pagesOf(book)).pages.single;

    // 𠮟 is two UTF-16 units, and PDFium reports a character box for each:
    // the text and the boxes stay paired, so no character after it lands on
    // its neighbour's box. And each phrase gets a box of its own, so taps
    // after a phrase space land on what is drawn there.
    final block = page.blocks.single;
    expect(block.lines, ['𠮟られた', 'ねこが', 'にげました。']);
    final points = page.imgWidth / 420; // pixels per point on the A5 page
    expect(
      [for (final quad in block.linesCoords) quad.first.first / points],
      [closeTo(30, 3), closeTo(130, 3), closeTo(210, 3)],
    );
  });

  testWidgets('opening a book whose words are missing segments them again', (
    tester,
  ) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final path = await writeFixture('graded_reader.pdf', textPdfBase64);
    final book = (await BookRepository(db).importPdf(path)).book;

    // A cache saved without word boxes, as a legacy or interrupted
    // segmentation leaves it: the reader rebuilds them as the book opens,
    // merging the big cache and decoding it off the UI isolate.
    final cacheFile = File(p.join(book.filePath, mangaPagesCacheFileName));
    final json = jsonDecode(await cacheFile.readAsString()) as Map;
    for (final page in json['pages'] as List) {
      for (final block in (page as Map)['blocks'] as List) {
        (block as Map).remove('words');
      }
    }
    await MangaCacheStore.reset(cacheFile, book.id, jsonEncode(json));
    expect(
      (await pagesOf(book)).pages.expand((page) => page.blocks).first.words,
      isEmpty,
    );

    await openReader(tester, db, book);

    final healed = await pagesOf(book);
    for (final block in healed.pages.expand((page) => page.blocks)) {
      expect(block.words, isNotEmpty);
    }
  });

  testWidgets('Delete OCR on a PDF brings its own text back', (tester) async {
    final l10n = await loadExpectedL10n();
    final db = createTestDatabase();
    addTearDown(db.close);
    final path = await writeFixture('graded_reader.pdf', textPdfBase64);
    final repo = BookRepository(db);
    final book = (await repo.importPdf(path)).book;
    final imported = await pagesOf(book);
    final backup = File(
      p.join(book.filePath, BookRepository.originalMokuroOcrBackupFileName),
    );
    expect(backup.existsSync(), isFalse, reason: 'no second copy at import');

    await tester.pumpWidget(
      buildIntegrationTestApp(db: db, home: const LibraryScreen()),
    );
    final tile = find.byKey(ValueKey('book-tile-${book.id}'));
    await pumpUntilVisible(tester, tile);

    // The PDF's own text is no OCR: there is nothing to delete.
    await longPressTile(tester, tile);
    expect(find.text(l10n.localOcrRecognize), findsOneWidget);
    await tester.pump(const Duration(seconds: 1)); // the sheet's file check
    expect(find.text(l10n.ocrRemoveActionTitle), findsNothing);
    await tester.tapAt(const Offset(20, 20));
    await tester.pump(const Duration(milliseconds: 400));

    // An OCR run backs the PDF's text up (as the OCR sheet does before any
    // run), then replaces it.
    await repo.backupOriginalMokuroOcrIfNeeded(book);
    expect(backup.existsSync(), isTrue);
    await MangaCacheStore.reset(
      File(p.join(book.filePath, mangaPagesCacheFileName)),
      book.id,
      jsonEncode(
        imported
            .copyWith(
              ocrSource: 'local',
              pages: [
                for (final page in imported.pages)
                  page.copyWith(blocks: const []),
              ],
            )
            .toJson(),
      ),
    );

    await longPressTile(tester, tile);
    await pumpUntilVisible(tester, find.text(l10n.ocrRemovePdfSubtitle));
    await tapSheetItem(tester, l10n.ocrRemoveActionTitle);
    expect(find.text(l10n.ocrRemovePdfBody), findsOneWidget);
    await tester.tap(
      find.widgetWithText(TextButton, l10n.ocrRemoveActionTitle),
    );
    await pumpUntilVisible(tester, find.text(l10n.ocrRemovedFromBook));

    final restored = await pagesOf(book);
    expect(restored.ocrSource, 'pdf');
    expect(restored.fromPdf, isTrue);
    for (final page in restored.pages) {
      expect(textOf(page), contains('今日は学校で日本語を勉強します。'));
    }
  });

  testWidgets('a PDF book turns its own way and remembers a new pick', (
    tester,
  ) async {
    final l10n = await loadExpectedL10n();
    final db = createTestDatabase();
    addTearDown(db.close);
    final path = await writeFixture('graded_reader.pdf', textPdfBase64);
    final book = (await BookRepository(db).importPdf(path)).book;

    await openReader(tester, db, book);
    expect(readsRightToLeft(tester), isTrue, reason: 'its own, not global');

    // Settings sheet: the direction row is this book's.
    await tester.tapAt(tester.getCenter(find.byType(MangaReaderScreen)));
    await pumpUntilVisible(tester, find.byIcon(Icons.settings));
    await tester.tap(find.byIcon(Icons.settings));
    await pumpUntilVisible(tester, find.byType(BottomSheet));
    // The sheet's list builds the row only once it is scrolled near: CI's
    // emulator is 320x640.
    await tester.scrollUntilVisible(
      find.text(l10n.readerReadingDirectionLtr),
      100,
      scrollable: find
          .descendant(
            of: find.byType(BottomSheet),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pump(const Duration(milliseconds: 500)); // lay out the scroll
    await tester.tap(find.text(l10n.readerReadingDirectionLtr));
    await tester.pump(const Duration(milliseconds: 500));

    expect(readsRightToLeft(tester), isFalse);
    final row = await (db.select(
      db.books,
    )..where((t) => t.id.equals(book.id))).getSingle();
    expect(row.overrideReadingDirection, 'ltr');
  });

  testWidgets('other manga turn the way their file declares', (tester) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final page = img.encodePng(img.Image(width: 300, height: 500));
    final archive = Archive();
    for (final name in ['0001.png', '0002.png']) {
      archive.addFile(ArchiveFile(name, page.length, page));
    }
    final cbz = p.join(tempDir.path, 'converted.cbz');
    await File(cbz).writeAsBytes(ZipEncoder().encode(archive));
    final repository = BookRepository(db);
    final imported = (await repository.importCbz(cbz)).book;
    // An EPUB converted to manga keeps its EPUB's direction on the row.
    await (db.update(db.books)..where((t) => t.id.equals(imported.id))).write(
      const BooksCompanion(pageProgressionDirection: Value('rtl')),
    );
    final book = (await repository.getBookById(imported.id))!;

    await openReader(tester, db, book);

    expect(readsRightToLeft(tester), isTrue);
  });

  testWidgets('manga that declare no direction keep the global one', (
    tester,
  ) async {
    final db = createTestDatabase();
    addTearDown(db.close);
    final page = img.encodePng(img.Image(width: 300, height: 500));
    final archive = Archive();
    for (final name in ['0001.png', '0002.png']) {
      archive.addFile(ArchiveFile(name, page.length, page));
    }
    final cbz = p.join(tempDir.path, 'plain.cbz');
    await File(cbz).writeAsBytes(ZipEncoder().encode(archive));
    final book = (await BookRepository(db).importCbz(cbz)).book;

    await openReader(tester, db, book);

    expect(readsRightToLeft(tester), isFalse);
  });
}
