import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/data/services/bgra_jpeg.dart';
import 'package:mekuru/features/manga/data/services/pdf_contents.dart';
import 'package:mekuru/features/manga/data/services/pdf_text_blocks.dart';
import 'package:pdfrx/pdfrx.dart';

/// A PDF opened for import: each page rendered to a JPEG, with the glyphs
/// drawn on it. PDFium (through pdfrx) on both platforms, so Android and
/// iOS see the same text layer.
class PdfPages {
  PdfPages._(this._document);

  final PdfDocument _document;

  /// Pixels per page: an A4 page gets 1682 x 2378, as an 11-inch tablet
  /// shows it. An import holds a few pages in memory at a time, 4 bytes a
  /// pixel.
  static const _pagePixels = 4000000;

  /// Image pixels per point for a page [width] x [height] points large.
  @visibleForTesting
  static double renderScale(double width, double height) =>
      math.sqrt(_pagePixels / (width * height));

  /// Opens [path]. Throws [PdfPasswordException] for an encrypted PDF and
  /// [PdfException] for one PDFium cannot read.
  static Future<PdfPages> open(String path) async {
    await pdfrxFlutterInitialize();
    return PdfPages._(await PdfDocument.openFile(path));
  }

  int get pageCount => _document.pages.length;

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

  /// Renders page [index] (0-based) and returns its size and glyphs, boxed
  /// in the image's pixels. The JPEG is encoded and written to [outPath] in
  /// another isolate; [written] completes once it is on disk.
  Future<({int width, int height, List<PdfGlyph> glyphs, Future<void> written})>
  render(int index, {required String outPath}) async {
    final page = _document.pages[index];
    final scale = renderScale(page.width, page.height);
    final image = await page.render(
      fullWidth: page.width * scale,
      fullHeight: page.height * scale,
    );
    if (image == null) throw const PdfException('page did not render');
    final (width, height) = (image.width, image.height);
    // pixels views native memory that dispose() frees: copy it once, into a
    // buffer the encoding isolate takes over without another copy.
    final pixels = TransferableTypedData.fromList([image.pixels]);
    image.dispose();
    final written = Isolate.run(
      () => _writeJpeg(pixels, width, height, outPath),
    );

    final text = await page.loadText();
    final glyphs = <PdfGlyph>[];
    if (text != null) {
      final size = Size(width.toDouble(), height.toDouble());
      final count = math.min(text.charRects.length, text.fullText.length);
      for (var i = 0; i < count; i++) {
        // PDF space to the image's pixels, turned with the page's /Rotate.
        final r = text.charRects[i].toRect(page: page, scaledPageSize: size);
        glyphs.add(
          PdfGlyph(text.fullText[i], r.left, r.top, r.right, r.bottom),
        );
      }
    }
    return (width: width, height: height, glyphs: glyphs, written: written);
  }

  Future<void> close() => _document.dispose();
}

Future<void> _writeJpeg(
  TransferableTypedData pixels,
  int width,
  int height,
  String path,
) => File(path).writeAsBytes(
  encodeBgraJpeg(
    pixels.materialize().asUint8List(),
    width,
    height,
    quality: 85,
  ),
);
