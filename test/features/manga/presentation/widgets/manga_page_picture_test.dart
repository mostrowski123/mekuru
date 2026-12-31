// Zoomed in on, a page of a PDF book is shown again with the pixels the zoom
// needs. PDFium draws the pages, as in the app.

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/data/services/pdf_pages.dart';
import 'package:mekuru/features/manga/presentation/widgets/manga_page_view.dart';
import 'package:path/path.dart' as p;

import '../../../../shared/fake_path_provider.dart';
import '../../../../shared/pdf_builder.dart';
import '../../../../test_app.dart';

void main() {
  late Directory dir;
  late MokuroBook book;

  /// A book of one page, [drawn] from its PDF or saved as a picture.
  Future<void> makeBook({required bool drawn}) async {
    dir = Directory.systemTemp.createTempSync('page_picture_');
    useFakePathProvider(dir.path);
    final images = Directory(p.join(dir.path, 'images'))..createSync();
    MokuroPage page({required bool drawn}) => MokuroPage(
      pageIndex: 0,
      imageFileName: 'p.jpg',
      imgWidth: 1681,
      imgHeight: 2379,
      blocks: const [],
      drawn: drawn,
    );
    MokuroBook bookOf(MokuroPage page) => MokuroBook(
      title: 'Book',
      imageDirPath: images.path,
      pages: [page],
      fromPdf: true,
    );
    book = bookOf(page(drawn: true));
    File(book.pdfPath).writeAsBytesSync(buildPdf(const [DrawnPage()]));
    if (drawn) return;
    await PdfPages.savePictures(book, book.pages);
    book = bookOf(page(drawn: false));
  }

  tearDown(() => dir.deleteSync(recursive: true));

  /// Lets PDFium and the decoder, which run outside the test's clock, finish.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 25)),
      );
      await tester.pump();
    }
  }

  Future<TransformationController> open(WidgetTester tester) async {
    // 500 x 700 at two pixels a point.
    tester.view
      ..physicalSize = const Size(1000, 1400)
      ..devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      buildLocalizedTestApp(
        home: MangaPageView(
          mokuroBook: book,
          pageIndex: 0,
          page: book.pages.single,
        ),
      ),
    );
    await settle(tester);
    return tester
        .widget<InteractiveViewer>(find.byType(InteractiveViewer))
        .transformationController!;
  }

  /// The pictures over one another: the page, then the detail.
  List<ui.Image> shown(WidgetTester tester) => [
    for (final raw in tester.widgetList<RawImage>(find.byType(RawImage)))
      ?raw.image,
  ];

  /// Zooms in [scale] times on the point [x], [y].
  void zoom(TransformationController transform, double scale, double x, y) {
    transform.value = Matrix4.identity()
      ..translateByDouble(-x * (scale - 1), -y * (scale - 1), 0, 1)
      ..scaleByDouble(scale, scale, 1, 1);
  }

  testWidgets('a drawn page has the pixels of the screen, then of the zoom, '
      'where it is on screen', (tester) async {
    await tester.runAsync(() => makeBook(drawn: true));
    final transform = await open(tester);

    // 700 high, so 494.6 wide.
    final page = shown(tester).single;
    expect((page.width, page.height), (989, 1400));

    zoom(transform, 3, 250, 350);
    await tester.pump(const Duration(milliseconds: 100));
    expect(shown(tester), hasLength(1), reason: 'still moving, maybe');
    await tester.pump(const Duration(milliseconds: 100));
    await settle(tester);

    // The page is wider than the screen now: the screen's pixels, one each.
    final detail = shown(tester).last;
    expect(shown(tester), hasLength(2));
    expect(detail.width, closeTo(1000, 2));
    expect(detail.height, closeTo(1400, 2));
    final onScreen = tester.getRect(find.byType(RawImage).last);
    expect(onScreen.left, closeTo(0, 1));
    expect(onScreen.right, closeTo(500, 1));

    transform.value = Matrix4.identity();
    await tester.pump();
    expect(shown(tester), hasLength(1));
  });

  testWidgets('a saved page is decoded whole once zoomed in on', (
    tester,
  ) async {
    await tester.runAsync(() => makeBook(drawn: false));
    final transform = await open(tester);
    final page = shown(tester).single;
    expect(page.width, lessThan(1681));

    zoom(transform, 3, 250, 350);
    await tester.pump(const Duration(milliseconds: 200));
    await settle(tester);
    expect(shown(tester).last.width, 1681);

    // There is nothing sharper: panning on does not decode it again.
    final detail = shown(tester).last;
    zoom(transform, 3, 200, 300);
    await tester.pump(const Duration(milliseconds: 200));
    await settle(tester);
    expect(shown(tester).last, same(detail));
  });
}
