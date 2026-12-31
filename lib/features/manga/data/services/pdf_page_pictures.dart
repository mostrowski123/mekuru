import 'dart:ffi';

import 'package:ffi/ffi.dart';
import 'package:pdfium_dart/pdfium_dart.dart';
import 'package:pdfrx/pdfrx.dart';

/// The pictures a PDF page holds: how many [pixels] they have together, and
/// the [density] of the largest, in pixels per square point of the page.
typedef PdfPagePictures = ({int pixels, double density});

/// The pictures of every page of [document], in page order. Reads what the
/// PDF says about them; none is decoded.
Future<List<PdfPagePictures>> pdfPagePictures(PdfDocument document) async {
  final handle = await document.useNativeDocumentHandle((handle) => handle);
  return [
    // On pdfrx's worker: PDFium must not be called from two threads at once.
    // A job for each page, so the reader's pages are drawn in between.
    for (var i = 0; i < document.pages.length; i++)
      await PdfrxEntryFunctions.instance.compute(_readPictures, (handle, i)),
  ];
}

final _pdfium = getPdfium(modulePath: Pdfrx.pdfiumModulePath);

PdfPagePictures _readPictures((int document, int page) args) => using((arena) {
  final page = _pdfium.FPDF_LoadPage(
    FPDF_DOCUMENT.fromAddress(args.$1),
    args.$2,
  );
  if (page == nullptr) return (pixels: 0, density: 0);
  try {
    final reader = _PictureReader(arena);
    final count = _pdfium.FPDFPage_CountObjects(page);
    for (var i = 0; i < count; i++) {
      reader.add(_pdfium.FPDFPage_GetObject(page, i));
    }
    return (pixels: reader.pixels, density: reader.density);
  } finally {
    _pdfium.FPDF_ClosePage(page);
  }
});

class _PictureReader {
  _PictureReader(Arena arena)
    : _width = arena<UnsignedInt>(),
      _height = arena<UnsignedInt>(),
      _matrix = arena<FS_MATRIX>();

  final Pointer<UnsignedInt> _width;
  final Pointer<UnsignedInt> _height;
  final Pointer<FS_MATRIX> _matrix;

  var pixels = 0;
  var density = 0.0;
  var _largest = 0;

  /// Adds [object] when it is a picture, or the pictures in it when it is a
  /// form (a group of objects), whose own matrix enlarges areas [enlarged]
  /// times. A form that holds itself ends at the [depth] limit.
  void add(FPDF_PAGEOBJECT object, [double enlarged = 1, int depth = 0]) {
    final type = _pdfium.FPDFPageObj_GetType(object);
    final isForm = type == FPDF_PAGEOBJ_FORM;
    if (!isForm && type != FPDF_PAGEOBJ_IMAGE) return;
    if (_pdfium.FPDFPageObj_GetMatrix(object, _matrix) == 0) return;
    final m = _matrix.ref;
    // An image fills the unit square, so this is its area on the page.
    final area = (m.a * m.d - m.b * m.c).abs() * enlarged;
    if (isForm) {
      if (depth == 4) return;
      final count = _pdfium.FPDFFormObj_CountObjects(object);
      for (var i = 0; i < count; i++) {
        add(_pdfium.FPDFFormObj_GetObject(object, i), area, depth + 1);
      }
      return;
    }
    if (_pdfium.FPDFImageObj_GetImagePixelSize(object, _width, _height) == 0) {
      return;
    }
    final size = _width.value * _height.value;
    pixels += size;
    if (size > _largest && area > 0) {
      _largest = size;
      density = size / area;
    }
  }
}
