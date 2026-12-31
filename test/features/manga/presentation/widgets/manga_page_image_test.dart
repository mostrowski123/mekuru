import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/presentation/widgets/manga_page_image.dart';

/// An A4 page of a PDF book, as the import keeps it.
MokuroPage _page({bool drawn = false}) => MokuroPage(
  pageIndex: 3,
  imageFileName: 'page_0004.jpg',
  imgWidth: 1681,
  imgHeight: 2379,
  blocks: const [],
  drawn: drawn,
);

ImageProvider _image(
  MokuroPage page,
  Size box, {
  bool fromPdf = true,
  double pixelRatio = 1,
  Rect? crop,
  double? scale,
}) => mangaPageImage(
  MokuroBook(
    title: 'Book',
    imageDirPath: '/books/1/images',
    pages: [page],
    fromPdf: fromPdf,
  ),
  page,
  box,
  pixelRatio: pixelRatio,
  crop: crop,
  scale: scale,
);

/// The size a saved page is decoded at to be shown [width] pixels wide.
(int?, int?) _decodedAt(double width, {required bool fromPdf}) {
  final image =
      _image(_page(), Size(width, 10000), fromPdf: fromPdf) as ResizeImage;
  return (image.width, image.height);
}

void main() {
  // libjpeg-turbo rounds a scaled picture up, in both directions. A size one
  // pixel off is resized after the decode, which blurs the text (MEKURU-3G).
  test('a saved PDF page is decoded at the next eighth of its size', () {
    expect(_decodedAt(1080, fromPdf: true), (1261, 1785)); // six eighths
    expect(_decodedAt(1320, fromPdf: true), (1471, 2082)); // seven
    expect(_decodedAt(1668, fromPdf: true), (1681, 2379)); // the whole page
  });

  test('a saved PDF page is never enlarged by the decode', () {
    expect(_decodedAt(2064, fromPdf: true), (1681, 2379));
  });

  test('any other page is decoded at the width it is shown', () {
    expect(_decodedAt(1080, fromPdf: false), (1080, null));
  });

  group('a page drawn from the PDF', () {
    PdfPageImage drawn(
      Size box, {
      double pixelRatio = 1,
      Rect? crop,
      double? scale,
    }) =>
        _image(
              _page(drawn: true),
              box,
              pixelRatio: pixelRatio,
              crop: crop,
              scale: scale,
            )
            as PdfPageImage;

    test('comes from the PDF beside the images', () {
      final image = drawn(const Size(834, 1194));
      expect(image.path, '/books/1/book.pdf');
      expect(image.pageIndex, 3);
    });

    test('has exactly the pixels it is shown with', () {
      // As wide as the screen of an 11-inch iPad, held upright.
      expect(drawn(const Size(834, 1194), pixelRatio: 2).size, (
        width: 1668,
        height: 2361,
      ));
      // On its side the page is as high as the screen, and no wider for it.
      expect(drawn(const Size(1194, 834), pixelRatio: 2).size, (
        width: 1179,
        height: 1669,
      ));
      // Cropped to its middle half, twice as large.
      expect(
        drawn(
          const Size(400, 10000),
          crop: const Rect.fromLTWH(420.25, 594.75, 840.5, 1189.5),
        ).size.width,
        800,
      );
    });

    test('of a pair is drawn at the scale the pair shares', () {
      expect(
        drawn(
          const Size(400, 600),
          crop: const Rect.fromLTWH(400, 600, 800, 1200),
          scale: 0.25,
        ).size.width,
        420,
      );
    });

    test('cropped to a short title is not drawn many screens large', () {
      final size = drawn(
        const Size(1024, 1366),
        pixelRatio: 2,
        crop: const Rect.fromLTWH(700, 300, 204, 68),
      ).size;
      expect(size.width * size.height, lessThan(9000000));
    });

    test('is one image wherever it is asked for alike', () {
      expect(drawn(const Size(400, 600)), drawn(const Size(400, 600)));
      expect(drawn(const Size(400, 600)), isNot(drawn(const Size(300, 600))));
    });
  });
}
