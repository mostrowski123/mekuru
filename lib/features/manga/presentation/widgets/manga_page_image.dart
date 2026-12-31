import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/platform/image_convert.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/data/services/pdf_page_drawer.dart';
import 'package:mekuru/features/manga/data/services/pdf_pages.dart';
import 'package:mekuru/shared/widgets/android_saf_image.dart';

/// [page]'s image, decoded to be shown in a [box] of logical pixels: from the
/// user's folder (SAF), from a file, or drawn from the book's PDF. The views,
/// the precache and the background all ask here, so each page is decoded once
/// for a box. [crop] is the part of the page that fills the box, by default
/// all of it, and [scale] the logical pixels per page pixel when that is not
/// what decides them.
ImageProvider mangaPageImage(
  MokuroBook book,
  MokuroPage page,
  Size box, {
  required double pixelRatio,
  Rect? crop,
  double? scale,
}) {
  final width = (box.width * pixelRatio).toInt();
  final safImagePath = book.safImagePathFor(page);
  if (safImagePath != null) {
    return ResizeImage(
      AndroidSafImageProvider(
        treeUri: book.safTreeUri,
        relativePath: safImagePath,
      ),
      width: width,
    );
  }
  final file = File('${book.imageDirPath}/${page.imageFileName}');
  if (!book.fromPdf) return fileImage(file, cacheWidth: width);
  final size = pdfPageSize(
    page,
    box,
    pixelRatio: pixelRatio,
    crop: crop,
    scale: scale,
  );
  if (page.drawn) return PdfPageImage(book.pdfPath, page.pageIndex, size);
  return ResizeImage(fileImage(file), width: size.width, height: size.height);
}

/// The size [mangaPageImage] gives [page] of a PDF book: a drawn page exactly
/// as large as it is shown, a saved one at the [jpegDecodeSize] for that.
PixelSize pdfPageSize(
  MokuroPage page,
  Size box, {
  required double pixelRatio,
  Rect? crop,
  double? scale,
}) {
  final region = crop?.size ?? Size(page.imgWidth * 1.0, page.imgHeight * 1.0);
  final perPixel =
      scale ??
      math.min(
        box.width / math.max(1, region.width),
        box.height / math.max(1, region.height),
      );
  final width = math.max(1, (page.imgWidth * perPixel * pixelRatio).round());
  if (!page.drawn) return jpegDecodeSize(page, width);
  final aspect = page.imgWidth / page.imgHeight;
  // Cropped to a line or two, a page would be drawn many screens large.
  final most = math.sqrt(PdfPages.maxPicturePixels * aspect).floor();
  final drawn = math.min(width, most);
  return (width: drawn, height: math.max(1, (drawn / aspect).round()));
}

/// The size to decode [page], a JPEG, at to show it [width] pixels wide: the
/// next eighth of its own size up. A JPEG decoder shrinks a picture by whole
/// eighths. Asked for any other size, the engine resizes what was decoded,
/// and that blurs text (MEKURU-3G), most of all on iOS.
PixelSize jpegDecodeSize(MokuroPage page, int width) {
  final eighths = (width * 8 / page.imgWidth).ceil().clamp(1, 8);
  return (
    width: (page.imgWidth * eighths / 8).ceil(),
    height: (page.imgHeight * eighths / 8).ceil(),
  );
}

/// A page drawn from the PDF at [path], [size] pixels large.
@immutable
class PdfPageImage extends ImageProvider<PdfPageImage> {
  const PdfPageImage(this.path, this.pageIndex, this.size);

  final String path;
  final int pageIndex;
  final PixelSize size;

  @override
  Future<PdfPageImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    PdfPageImage key,
    ImageDecoderCallback decode,
  ) => OneFrameImageStreamCompleter(_draw());

  Future<ImageInfo> _draw() async {
    try {
      final image = await PdfPageDrawer.draw(
        path,
        pageIndex,
        width: size.width,
        height: size.height,
      );
      return ImageInfo(image: image);
    } catch (_) {
      // Not kept as failed: drawn again when the page is next shown.
      scheduleMicrotask(() => PaintingBinding.instance.imageCache.evict(this));
      rethrow;
    }
  }

  @override
  bool operator ==(Object other) =>
      other is PdfPageImage &&
      other.path == path &&
      other.pageIndex == pageIndex &&
      other.size == size;

  @override
  int get hashCode => Object.hash(path, pageIndex, size);

  @override
  String toString() => 'PdfPageImage(page $pageIndex, $size)';
}
