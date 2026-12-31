import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/data/services/pdf_page_drawer.dart';
import 'package:mekuru/features/manga/data/services/pdf_pages.dart';
import 'package:path/path.dart' as p;

import '../../shared/fake_path_provider.dart';
import '../../shared/pdf_builder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('pdf_pages_');
    useFakePathProvider(dir.path);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  String write(List<PdfTestPage> pages) => (File(
    p.join(dir.path, 'test.pdf'),
  )..writeAsBytesSync(buildPdf(pages))).path;

  /// The width each page's picture is saved with, null for a page the reader
  /// draws from the PDF.
  Future<List<int?>> savedWidths(List<PdfTestPage> pages) async {
    final pdf = await PdfPages.open(write(pages));
    final plan = await pdf.plan();
    final widths = [
      for (final (i, pixels) in plan.indexed)
        pixels == null ? null : pdf.sizeOf(i, pixels).width,
    ];
    await pdf.close();
    return widths;
  }

  test('an A4 page is as sharp as an 11-inch iPad shows it, either way up', () {
    // The screen is 1668 x 2388 pixels (MEKURU-3G). A landscape page is often
    // two scanned as one: it needs as many pixels, not the same width.
    final upright = PdfPages.fitPixels(595, 842, 4000000);
    final landscape = PdfPages.fitPixels(842, 595, 4000000);
    expect(upright.width, greaterThanOrEqualTo(1668));
    expect(landscape.height, greaterThanOrEqualTo(1668));
  });

  test('a scan keeps the resolution it has, up to 300 dpi', () async {
    expect(
      await savedWidths(const [
        ScannedPage(2100, 2972), // 254 dpi
        ScannedPage(4960, 7016), // 600 dpi
        ScannedPage(4960, 7016, inForm: true),
        DrawnPage(),
        DrawnPage(),
        DrawnPage(),
      ]),
      [closeTo(2100, 2), closeTo(2480, 2), closeTo(2480, 2), null, null, null],
    );
  });

  test('a small picture is quick to draw, so it is not saved', () async {
    expect(await savedWidths(const [ScannedPage(1240, 1754)]), [null]);
  });

  test('a book of scans saves its odd page of text too', () async {
    expect(
      await savedWidths(const [
        DrawnPage(),
        ScannedPage(2480, 3508),
        ScannedPage(2480, 3508),
      ]),
      [closeTo(1681, 2), closeTo(2480, 2), closeTo(2480, 2)],
    );
  });

  test('part of a page is drawn as it is on the whole page', () async {
    final path = write(const [DrawnPage()]);
    addTearDown(PdfPageDrawer.keepOpen(path));
    Future<Uint8List> pixels(Image image) async =>
        (await image.toByteData())!.buffer.asUint8List();

    final whole = await PdfPageDrawer.draw(path, 0, width: 600, height: 849);
    // Across the left end of the bars and the white margin beside it.
    const part = Rect.fromLTWH(40, 300, 200, 100);
    final drawn = await PdfPageDrawer.draw(
      path,
      0,
      width: 600,
      height: 849,
      part: part,
    );

    expect((drawn.width, drawn.height), (200, 100));
    final (all, some) = (await pixels(whole), await pixels(drawn));
    expect(some.toSet().length, greaterThan(1), reason: 'not a blank part');
    for (var y = 0; y < 100; y++) {
      final from = ((y + 300) * 600 + 40) * 4;
      expect(
        some.sublist(y * 200 * 4, (y + 1) * 200 * 4),
        all.sublist(from, from + 200 * 4),
        reason: 'row $y',
      );
    }
  });

  test('a page is drawn with the PDF kept open or not', () async {
    final path = write(const [DrawnPage()]);
    Future<int> width() async =>
        (await PdfPageDrawer.draw(path, 0, width: 60, height: 85)).width;

    expect(await width(), 60);
    final close = PdfPageDrawer.keepOpen(path);
    expect(await Future.wait([width(), width()]), [60, 60]);
    // The reader goes away with a page on its way.
    final last = width();
    close();
    expect(await last, 60);
    expect(await width(), 60);
  });

  test(
    'a cancelled scan does not wait for the pictures of every page',
    () async {
      write(const [DrawnPage(), DrawnPage(), DrawnPage()]);
      final book = MokuroBook(
        title: 'Book',
        imageDirPath: (Directory(
          p.join(dir.path, 'images'),
        )..createSync()).path,
        pages: [
          for (var i = 0; i < 3; i++)
            MokuroPage(
              pageIndex: i,
              imageFileName: '$i.jpg',
              imgWidth: 60,
              imgHeight: 85,
              blocks: const [],
              drawn: true,
            ),
        ],
        fromPdf: true,
      );
      File(p.join(dir.path, 'test.pdf')).renameSync(book.pdfPath);
      var asked = 0;
      await PdfPages.savePictures(book, book.pages, stopped: () => ++asked > 1);
      expect(Directory(book.imageDirPath).listSync(), hasLength(1));
    },
  );

  test('a PDF that was missing is opened once it is there', () async {
    final path = p.join(dir.path, 'test.pdf');
    addTearDown(PdfPageDrawer.keepOpen(path));
    await expectLater(
      PdfPageDrawer.draw(path, 0, width: 60, height: 85),
      throwsA(anything),
    );
    write(const [DrawnPage()]);
    final image = await PdfPageDrawer.draw(path, 0, width: 60, height: 85);
    expect(image.width, 60);
  });
}
