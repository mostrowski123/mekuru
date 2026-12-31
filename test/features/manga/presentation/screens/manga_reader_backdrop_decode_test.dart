// In Spread view the Auto and Blur backgrounds take the page on screen from
// the image the spread already decoded: a page turn reads and decodes each
// page once, also for a book in the user's folder, whose pages come through
// a method channel.

import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/core/database/database_provider.dart';
import 'package:mekuru/features/library/data/repositories/book_repository.dart';
import 'package:mekuru/features/library/presentation/providers/library_providers.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/presentation/providers/manga_reader_providers.dart';
import 'package:mekuru/features/manga/presentation/providers/ocr_progress_provider.dart';
import 'package:mekuru/features/manga/presentation/providers/pro_access_provider.dart';
import 'package:mekuru/features/manga/presentation/screens/manga_reader_screen.dart';
import 'package:mekuru/features/manga/presentation/widgets/manga_backdrop.dart';
import 'package:mekuru/features/manga/presentation/widgets/manga_page_picture.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';
import 'package:mekuru/features/reader/presentation/providers/reader_providers.dart';
import 'package:mekuru/features/reader/presentation/widgets/reader_page_navigation.dart';
import 'package:mekuru/l10n/generated/app_localizations_en.dart';
import 'package:mekuru/main.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
// ignore: depend_on_referenced_packages
import 'package:wakelock_plus_platform_interface/wakelock_plus_platform_interface.dart';

import '../../../../shared/fake_path_provider.dart';
import '../../../../shared/pdf_builder.dart';
import '../../../../shared/reader_settings_test_helpers.dart';
import '../../../../shared/saf_image_fixtures.dart';
import '../../../../shared/test_database.dart';
import '../../../../test_app.dart';

/// Keeps the reader's saves out of the test database.
class _NoProgress extends BookRepository {
  _NoProgress(super.db);

  @override
  Future<void> updateProgress(
    int bookId,
    String cfi, {
    double? progress,
    String? href,
    double? hrefProgression,
  }) async {}
}

final _book = Book(
  id: 1,
  isFavorite: false,
  title: 'Manga',
  filePath: '/unused',
  bookType: 'manga',
  totalPages: 5,
  readProgress: 0,
  dateAdded: DateTime(2026, 11, 22),
);

/// Opens five portrait pages from the user's folder, in Spread view read
/// right to left: [0], [2,1], [4,3].
Future<void> _openReader(
  WidgetTester tester,
  MangaBackground background, {
  MangaViewMode viewMode = MangaViewMode.twoPageSpread,
  bool fromPdf = false,
  Directory? drawnFrom,
  bool autoCrop = false,
}) async {
  SharedPreferences.setMockInitialValues({
    'reader.manga_page_turn_animation': false,
    'reader.manga_view_mode': viewMode.storageValue,
    'reader.manga_background': background.storageValue,
    'reader.manga_auto_crop': autoCrop,
  });
  final db = createTestDatabase();
  addTearDown(db.close);
  final container = ProviderContainer(
    overrides: [
      databaseProvider.overrideWithValue(db),
      bookRepositoryProvider.overrideWithValue(_NoProgress(db)),
      mangaPagesProvider(_book.id).overrideWith((ref) async {
        // After the saved settings, so no page is shown in Single view first.
        await Future<void>.delayed(const Duration(milliseconds: 100));
        if (drawnFrom != null) {
          return MokuroBook(
            title: 'Book',
            imageDirPath: p.join(drawnFrom.path, 'images'),
            fromPdf: true,
            autoCropVersion: MokuroBook.currentAutoCropVersion,
            pages: [
              for (var i = 0; i < 5; i++)
                MokuroPage(
                  pageIndex: i,
                  imageFileName: 'p$i.jpg',
                  imgWidth: 1681,
                  imgHeight: 2379,
                  blocks: const [],
                  drawn: true,
                  // No two pages have the same margins.
                  contentBounds: Rect.fromLTRB(
                    200 + i * 20,
                    300 + i * 30,
                    1400,
                    2000,
                  ),
                ),
            ],
          );
        }
        return MokuroBook(
          title: 'Manga',
          imageDirPath: '/unused',
          safTreeUri: 'content://tree/test',
          safImageDirRelativePath: 'imgs',
          fromPdf: fromPdf,
          pages: [
            for (var i = 0; i < 5; i++)
              MokuroPage(
                pageIndex: i,
                imageFileName: 'p$i.png',
                imgWidth: 100,
                imgHeight: 150,
                blocks: const [],
              ),
          ],
        );
      }),
      ocrProgressProvider(_book.id).overrideWith((ref) => Stream.value(null)),
      readerBrightnessProvider.overrideWith(FakeReaderBrightnessNotifier.new),
      proUnlockedProvider.overrideWith(() => FakeProUnlockedNotifier(autoCrop)),
    ],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: buildLocalizedTestApp(home: MangaReaderScreen(book: _book)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  late WakelockPlusPlatformInterface originalWakelock;
  late List<String> readPaths;

  setUp(() {
    originalWakelock = WakelockPlusPlatformInterface.instance;
    WakelockPlusPlatformInterface.instance = NoWakelock();
    readPaths = stubSafImageReads();
  });
  tearDown(() {
    WakelockPlusPlatformInterface.instance = originalWakelock;
    clearSafImageStub();
  });

  /// How many times each page was read, by page index.
  Map<int, int> reads() => {
    for (var i = 0; i < 5; i++)
      i: readPaths.where((path) => path == 'imgs/p$i.png').length,
  };

  for (final background in [MangaBackground.blur, MangaBackground.auto]) {
    testWidgets('Spread view, ${background.name} background: each page on '
        'screen is read once', (tester) async {
      await _openReader(tester, background);
      expect(find.byType(MangaBackdrop), findsOneWidget);
      // The cover, alone on screen, and the next spread, built ahead.
      final onOpen = reads();

      // A tap at the left edge: forward, right to left.
      await tester.tapAt(const Offset(20, 300));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<ReaderPageSemantics>(find.byType(ReaderPageSemantics))
            .label,
        AppLocalizationsEn().readerPageOf(page: 2, total: 5),
      );
      // Pages 1 and 2 on screen, the background showing page 1, and the
      // spread after them built ahead.
      expect(
        [onOpen, reads()],
        [
          {0: 1, 1: 1, 2: 1, 3: 0, 4: 0},
          {0: 1, 1: 1, 2: 1, 3: 1, 4: 1},
        ],
      );

      // Closing the reader lets the progress sync's debounce run out.
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    });
  }

  for (final (fromPdf, ahead) in [(false, 3), (true, 2)]) {
    testWidgets('Single view, ${fromPdf ? 'a PDF' : 'a manga'}: the next '
        '$ahead pages are read ahead', (tester) async {
      await _openReader(
        tester,
        MangaBackground.black,
        viewMode: MangaViewMode.singlePage,
        fromPdf: fromPdf,
      );
      // Pages of a PDF are larger: the image cache holds fewer on an iPad.
      expect(reads(), {for (var i = 0; i < 5; i++) i: i <= ahead ? 1 : 0});

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
    });
  }

  // The page view, the read-ahead and the background each ask for a page by
  // the size it is shown at. Any that asked for another would draw it twice.
  for (final viewMode in MangaViewMode.values) {
    for (final (name, screen) in [
      ('upright', const Size(834, 1194)),
      ('on its side', const Size(1194, 834)),
    ]) {
      for (final autoCrop in [false, true]) {
        testWidgets('${viewMode.name}, $name${autoCrop ? ', cropped' : ''}: '
            'each page of a PDF is drawn once', (tester) async {
          tester.view
            ..physicalSize = screen
            ..devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          final dir = Directory.systemTemp.createTempSync('drawn_once_');
          addTearDown(() => dir.deleteSync(recursive: true));
          useFakePathProvider(dir.path);
          File(p.join(dir.path, mangaPdfFileName)).writeAsBytesSync(
            buildPdf([for (var i = 0; i < 5; i++) const DrawnPage()]),
          );
          final cache = PaintingBinding.instance.imageCache..clear();

          await _openReader(
            tester,
            MangaBackground.blur,
            viewMode: viewMode,
            drawnFrom: dir,
            autoCrop: autoCrop,
          );
          final pages = <int>{};
          Future<void> drawAll({required int current}) async {
            // PDFium runs outside the test's clock.
            for (var i = 0; i < 100 && cache.pendingImageCount > 0; i++) {
              await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 20)),
              );
              await tester.pump();
            }
            pages.addAll([
              for (final picture in tester.widgetList<MangaPagePicture>(
                find.byType(MangaPagePicture, skipOffstage: false),
              ))
                picture.page.pageIndex,
              // Read ahead; the spread view builds its neighbours instead.
              if (viewMode != MangaViewMode.twoPageSpread) ...[
                current + 1,
                current + 2,
              ],
            ]);
            expect(pages, contains(current));
            expect(cache.currentSize, pages.length);
          }

          await drawAll(current: 0);
          if (viewMode == MangaViewMode.scroll) {
            // On to the page that was read ahead.
            tester
                .state<ScrollableState>(find.byType(Scrollable).first)
                .position
                .jumpTo(screen.width * 2379 / 1681 + 10);
            await tester.pump();
            await drawAll(current: 1);
          }

          await tester.pumpWidget(const SizedBox());
          await tester.pump(const Duration(seconds: 3));
        });
      }
    }
  }
}
