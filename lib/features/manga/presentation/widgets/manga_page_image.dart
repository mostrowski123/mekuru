import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:mekuru/core/platform/image_convert.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/shared/widgets/android_saf_image.dart';

/// [page]'s image, decoded to be shown [width] physical pixels wide, from the
/// user's folder (SAF) or from a file. The views, the precache and the
/// background all ask here, so each page is decoded once for a width.
ImageProvider mangaPageImage(MokuroBook book, MokuroPage page, int width) {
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
  final size = jpegDecodeSize(page, width);
  return ResizeImage(fileImage(file), width: size.width, height: size.height);
}

/// The size to decode [page], a JPEG, at to show it [width] pixels wide: the
/// next eighth of its own size up. A JPEG decoder shrinks a picture by whole
/// eighths. Asked for any other size, the engine resizes what was decoded,
/// and that blurs text (MEKURU-3G), most of all on iOS.
@visibleForTesting
({int width, int height}) jpegDecodeSize(MokuroPage page, int width) {
  final eighths = (width * 8 / page.imgWidth).ceil().clamp(1, 8);
  return (
    width: (page.imgWidth * eighths / 8).ceil(),
    height: (page.imgHeight * eighths / 8).ceil(),
  );
}
