import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/presentation/widgets/manga_page_image.dart';

/// An A4 page of a PDF book, as the import saves it.
const _page = MokuroPage(
  pageIndex: 0,
  imageFileName: 'page_0001.jpg',
  imgWidth: 1681,
  imgHeight: 2379,
  blocks: [],
);

/// The size [_page] is decoded at to be shown [width] pixels wide.
(int?, int?) _decodedAt(int width, {required bool fromPdf}) {
  final book = MokuroBook(
    title: 'Book',
    imageDirPath: '/books/1/images',
    pages: const [_page],
    fromPdf: fromPdf,
  );
  final image = mangaPageImage(book, _page, width) as ResizeImage;
  return (image.width, image.height);
}

void main() {
  // libjpeg-turbo rounds a scaled picture up, in both directions. A size one
  // pixel off is resized after the decode, which blurs the text (MEKURU-3G).
  test('a PDF page is decoded at the next eighth of its size', () {
    expect(_decodedAt(1080, fromPdf: true), (1261, 1785)); // six eighths
    expect(_decodedAt(1320, fromPdf: true), (1471, 2082)); // seven
    expect(_decodedAt(1668, fromPdf: true), (1681, 2379)); // the whole page
  });

  test('a PDF page is never enlarged by the decode', () {
    expect(_decodedAt(2064, fromPdf: true), (1681, 2379));
  });

  test('any other page is decoded at the width it is shown', () {
    expect(_decodedAt(1080, fromPdf: false), (1080, null));
  });
}
