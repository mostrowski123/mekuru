import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/core/utils/atomic_file.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/data/services/bgra_jpeg.dart';
import 'package:mekuru/features/manga/data/services/pdf_contents.dart';
import 'package:mekuru/features/manga/data/services/pdf_page_pictures.dart';
import 'package:mekuru/features/manga/data/services/pdf_text_blocks.dart';
import 'package:path/path.dart' as p;
import 'package:pdfrx/pdfrx.dart';

/// A page's size in pixels.
typedef PixelSize = ({int width, int height});

/// A PDF opened for import, or for the picture files that OCR and the CBZ
/// export read. PDFium (through pdfrx) on both platforms, so Android and iOS
/// see the same text layer.
class PdfPages {
  PdfPages._(this._document);

  final PdfDocument _document;

  /// Pixels of a page: an A4 page gets 1682 x 2378, as an 11-inch tablet
  /// shows it.
  static const _pagePixels = 4000000.0;

  /// The most a page's picture is saved with, or drawn with for the screen: A4
  /// at 300 dpi. An import holds this many pixels in memory while they are
  /// encoded, 4 bytes each.
  static const maxPicturePixels = 2480 * 3508;

  /// With this many pixels in pictures, a page is too slow to draw as it is
  /// turned to: a phone takes a second for two scanned pages, and several for
  /// JPEG 2000. Saved as one JPEG it takes a quarter of that, or less.
  static const _slowPixels = 3000000;

  /// Opens [path]. Throws [PdfPasswordException] for an encrypted PDF and
  /// [PdfException] for one PDFium cannot read. Without [measured], which
  /// takes seconds in a long book, pages can only be saved as pictures.
  static Future<PdfPages> open(String path, {bool measured = true}) async {
    await pdfrxFlutterInitialize();
    return PdfPages._(
      await PdfDocument.openFile(path, useProgressiveLoading: !measured),
    );
  }

  int get pageCount => _document.pages.length;

  /// How the book keeps each page: the pixels its picture is saved with, or
  /// null for a page the reader draws from the PDF.
  Future<List<double?>> plan() async => planPages(
    await pdfPagePictures(_document),
    [for (final page in _document.pages) page.width * page.height],
  );

  /// [plan] for pages with these [pictures] and [areas] in square points. A
  /// scan keeps the resolution it has, up to [maxPicturePixels].
  ///
  /// The PDF is a second copy of every scan in it, so a book that is mostly
  /// scans does not keep it for the odd page of text.
  @visibleForTesting
  static List<double?> planPages(
    List<PdfPagePictures> pictures,
    List<double> areas,
  ) {
    final plan = [
      for (final (i, page) in pictures.indexed)
        page.pixels < _slowPixels
            ? null
            : (page.density * areas[i]).clamp(
                _pagePixels,
                maxPicturePixels.toDouble(),
              ),
    ];
    final drawn = plan.where((pixels) => pixels == null).length;
    if (drawn * 2 >= plan.length) return plan;
    return [for (final pixels in plan) pixels ?? _pagePixels];
  }

  /// The size of page [index] with [pixels] of them, by default what a drawn
  /// page's words are laid out on.
  PixelSize sizeOf(int index, [double? pixels]) {
    final page = _document.pages[index];
    return fitPixels(page.width, page.height, pixels ?? _pagePixels);
  }

  @visibleForTesting
  static PixelSize fitPixels(double width, double height, double pixels) {
    final scale = math.sqrt(pixels / (width * height));
    return (width: (width * scale).toInt(), height: (height * scale).toInt());
  }

  /// The PDF's outline as a table of contents: empty when it has none, or
  /// none PDFium can read, which must not cost the user the book.
  Future<List<MangaContentsEntry>> contents() async {
    try {
      return pdfContents(await _document.loadOutline(), pageCount: pageCount);
    } catch (e) {
      logFailure('manga.pdf_contents_failed', e);
      return const [];
    }
  }

  /// The glyphs on page [index], boxed in pixels of the page at [size].
  Future<List<PdfGlyph>> glyphs(int index, PixelSize size) async {
    final page = _document.pages[index];
    final text = await page.loadText();
    if (text == null) return const [];
    final scaled = Size(size.width.toDouble(), size.height.toDouble());
    final count = math.min(text.charRects.length, text.fullText.length);
    return [
      for (var i = 0; i < count; i++)
        // PDF space to the image's pixels, turned with the page's /Rotate.
        if (text.charRects[i].toRect(page: page, scaledPageSize: scaled)
            case final r)
          PdfGlyph(text.fullText[i], r.left, r.top, r.right, r.bottom),
    ];
  }

  final _writing = <({Future<void> written, int pixels})>[];

  /// Saves page [index] at [size] as a JPEG at [path]. Done once the next page
  /// may be rendered: pages are encoded and written in other isolates
  /// meanwhile, and [picturesWritten] completes when all of them are there.
  Future<void> savePicture(int index, PixelSize size, String path) async {
    final image = await _document.pages[index].render(
      fullWidth: size.width.toDouble(),
      fullHeight: size.height.toDouble(),
    );
    if (image == null) throw const PdfException('page did not render');
    // pixels views native memory that dispose() frees: copy it once, into a
    // buffer the encoding isolate takes over without another copy.
    final pixels = TransferableTypedData.fromList([image.pixels]);
    image.dispose();
    final written = Isolate.run(() => _writeJpeg(pixels, size, path));
    // ignore(): a failure surfaces when it is awaited, not as an unhandled
    // error before that.
    _writing.add((
      written: written..ignore(),
      pixels: size.width * size.height,
    ));
    while (_writing.fold(0, (sum, page) => sum + page.pixels) >
        maxPicturePixels) {
      await _writing.removeAt(0).written;
    }
  }

  Future<void> picturesWritten() =>
      Future.wait([for (final page in _writing) page.written]);

  Future<void> close() => _document.dispose();

  /// Gives those of [pages] that the reader draws from the PDF the image file
  /// other pages have, for an OCR job, which reads files in the background.
  /// Ends early once [stopped] says so.
  // shortcut: they stay after the scan; delete them with the last page read if
  // scanned PDFs take too much room.
  static Future<void> savePictures(
    MokuroBook book,
    Iterable<MokuroPage> pages, {
    bool Function()? stopped,
  }) async {
    final drawn = [
      for (final page in pages)
        if (page.drawn) page,
    ];
    if (drawn.isEmpty) return;
    await _inTurn(() => _savePictures(book, _missing(book, drawn), stopped));
  }

  /// Runs [action] while each of [pages] has its image file.
  static Future<T> withPictures<T>(
    MokuroBook book,
    Iterable<MokuroPage> pages,
    Future<T> Function() action,
  ) => _inTurn(() async {
    final lent = _missing(book, pages);
    try {
      await _savePictures(book, lent);
      return await action();
    } finally {
      for (final (page: _, :file) in lent) {
        if (file.existsSync()) await file.delete();
      }
    }
  });

  /// One after another: a scan must not count on a file that [withPictures]
  /// is about to delete.
  static Future<T> _inTurn<T>(Future<T> Function() action) async {
    while (_turn != null) {
      await _turn;
    }
    final turn = Completer<void>();
    _turn = turn.future;
    try {
      return await action();
    } finally {
      _turn = null;
      turn.complete();
    }
  }

  static Future<void>? _turn;

  static List<({MokuroPage page, File file})> _missing(
    MokuroBook book,
    Iterable<MokuroPage> pages,
  ) => [
    for (final page in pages)
      if (page.drawn)
        if (File(p.join(book.imageDirPath, page.imageFileName)) case final file
            when !file.existsSync())
          (page: page, file: file),
  ];

  static Future<void> _savePictures(
    MokuroBook book,
    List<({MokuroPage page, File file})> missing, [
    bool Function()? stopped,
  ]) async {
    if (missing.isEmpty) return;
    final pdf = await open(book.pdfPath, measured: false);
    try {
      for (final (:page, :file) in missing) {
        if (stopped?.call() ?? false) return;
        final size = (width: page.imgWidth, height: page.imgHeight);
        await pdf.savePicture(page.pageIndex, size, file.path);
      }
    } finally {
      // Also after a failure: none may be written once this is over.
      await pdf.picturesWritten().whenComplete(pdf.close);
    }
  }
}

Future<void> _writeJpeg(
  TransferableTypedData pixels,
  PixelSize size,
  String path,
) => writeBytesAtomic(
  File(path),
  encodeBgraJpeg(
    pixels.materialize().asUint8List(),
    size.width,
    size.height,
    quality: 85,
  ),
);
