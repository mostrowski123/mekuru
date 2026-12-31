import 'dart:ui' as ui;

import 'package:mekuru/core/services/usage_telemetry.dart';
import 'package:pdfrx/pdfrx.dart';

/// Draws the pages of a PDF book for the screen (`MokuroPage.drawn`).
abstract final class PdfPageDrawer {
  // Opens it without reading every page's size first, which takes seconds in
  // a long book: the import noted them.
  static PdfDocumentListenable _document(String path) =>
      PdfDocumentRefFile(path).resolveListenable();

  /// Keeps the PDF at [path] open from one page to the next, until the
  /// returned function is called.
  static void Function() keepOpen(String path) =>
      _document(path).addListener(() {});

  /// Draws page [pageIndex] of the PDF at [path], [width] x [height] pixels
  /// large, or only [part] of it, in those pixels.
  static Future<ui.Image> draw(
    String path,
    int pageIndex, {
    required int width,
    required int height,
    ui.Rect? part,
  }) async {
    final area = part ?? ui.Rect.fromLTWH(0, 0, width * 1.0, height * 1.0);
    final pdf = _document(path);
    try {
      // While it is kept open, a PDF that did not open stays that way.
      if (pdf.error != null) await pdf.load(forceReload: true);
      final drawn = await pdf.useDocument((document) async {
        final image = await document.pages[pageIndex].render(
          x: area.left.toInt(),
          y: area.top.toInt(),
          width: area.width.toInt(),
          height: area.height.toInt(),
          fullWidth: width.toDouble(),
          fullHeight: height.toDouble(),
        );
        try {
          return await image?.createImage();
        } finally {
          image?.dispose();
        }
      });
      if (drawn != null) return drawn;
      throw pdf.error ?? const PdfException('page did not draw');
    } catch (e) {
      logFailure('manga.pdf_page_draw_failed', e);
      rethrow;
    }
  }
}
