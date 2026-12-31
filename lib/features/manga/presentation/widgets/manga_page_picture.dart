import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:mekuru/features/manga/data/models/mokuro_models.dart';
import 'package:mekuru/features/manga/data/services/pdf_page_drawer.dart';
import 'package:mekuru/features/manga/presentation/utils/crop_display_geometry.dart';
import 'package:mekuru/features/manga/presentation/widgets/manga_page_image.dart';
import 'package:mekuru/features/manga/presentation/widgets/manga_zoom_viewer.dart';

/// [page] as the page and the spread view show it: its [image], fitted by
/// [fit], and over a PDF's page the sharper picture of what is zoomed in on.
class MangaPagePicture extends StatelessWidget {
  const MangaPagePicture({
    super.key,
    required this.book,
    required this.page,
    required this.image,
    this.fit = BoxFit.contain,
    this.errorBuilder,
  });

  final MokuroBook book;
  final MokuroPage page;

  /// From [mangaPageImage].
  final ImageProvider image;
  final BoxFit fit;
  final ImageErrorWidgetBuilder? errorBuilder;

  @override
  Widget build(BuildContext context) {
    final picture = Image(
      image: image,
      fit: fit,
      filterQuality: FilterQuality.medium,
      errorBuilder: errorBuilder,
    );
    if (!book.fromPdf) return picture;
    return Stack(
      fit: StackFit.expand,
      children: [
        picture,
        Center(
          child: AspectRatio(
            aspectRatio: page.imgWidth / page.imgHeight,
            child: _ZoomedDetail(
              book: book,
              page: page,
              savedWidth: switch (image) {
                ResizeImage(:final width?) => width,
                _ => 0,
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Lies over a PDF's page, exactly as large. Once a zoom or a pan has come to
/// rest it shows that page again with the pixels the zoom needs: a drawn page
/// only where it is on screen, a saved one whole.
class _ZoomedDetail extends StatefulWidget {
  const _ZoomedDetail({
    required this.book,
    required this.page,
    required this.savedWidth,
  });

  final MokuroBook book;
  final MokuroPage page;

  /// How many pixels wide a saved page is decoded below.
  final int savedWidth;

  @override
  State<_ZoomedDetail> createState() => _ZoomedDetailState();
}

/// A picture of the [part] of a page it shows, in pixels of a page
/// [pageWidth] wide.
typedef _Detail = ({ui.Image image, Rect part, int pageWidth});

class _ZoomedDetailState extends State<_ZoomedDetail> {
  /// How long the page must lie still: a pinch or a fling changes the zoom on
  /// every frame.
  static const _rest = Duration(milliseconds: 150);

  MangaZoomScope? _zoom;
  Timer? _atRest;
  _Detail? _detail;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final zoom = MangaZoomScope.maybeOf(context);
    if (zoom?.transform == _zoom?.transform) return;
    _zoom?.transform.removeListener(_onZoom);
    zoom?.transform.addListener(_onZoom);
    _zoom = zoom;
  }

  @override
  void didUpdateWidget(_ZoomedDetail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page.pageIndex != widget.page.pageIndex) _show(null);
  }

  @override
  void dispose() {
    _zoom?.transform.removeListener(_onZoom);
    _atRest?.cancel();
    _detail?.image.dispose();
    super.dispose();
  }

  void _show(_Detail? detail) {
    _detail?.image.dispose();
    _detail = detail;
  }

  void _onZoom() {
    _atRest?.cancel();
    _atRest = null;
    if (_zoom!.isZoomed) {
      _atRest = Timer(_rest, _sharpen);
    } else if (_detail != null) {
      setState(() => _show(null));
    }
  }

  Future<void> _sharpen() async {
    final rest = _atRest;
    final box = context.findRenderObject()! as RenderBox;
    final viewer = _zoom!.viewer.findRenderObject()! as RenderBox;
    final onScreen = MatrixUtils.inverseTransformRect(
      box.getTransformTo(viewer),
      Offset.zero & viewer.size,
    ).intersect(Offset.zero & box.size);
    if (onScreen.isEmpty) return; // the other page of a spread
    final pageWidth =
        (box.size.width *
                _zoom!.transform.value.getMaxScaleOnAxis() *
                MediaQuery.devicePixelRatioOf(context))
            .round();
    try {
      final detail = widget.page.drawn
          ? await _drawPart(
              imageRectToOverlay(
                onScreen,
                scale: pageWidth / box.size.width,
                offsetX: 0,
                offsetY: 0,
              ),
              pageWidth,
            )
          : await _decodeWhole(pageWidth);
      if (detail == null) return;
      // Moved on since: the next rest asks again.
      if (!mounted || rest != _atRest) return detail.image.dispose();
      setState(() => _show(detail));
    } catch (_) {
      // The page below stays, as sharp as it was.
    }
  }

  Future<_Detail?> _drawPart(Rect visible, int pageWidth) async {
    // Whole pixels, or it would be drawn between the screen's.
    final part = Rect.fromLTRB(
      visible.left.floorToDouble(),
      visible.top.floorToDouble(),
      visible.right.ceilToDouble(),
      visible.bottom.ceilToDouble(),
    );
    final image = await PdfPageDrawer.draw(
      widget.book.pdfPath,
      widget.page.pageIndex,
      width: pageWidth,
      height: (pageWidth * widget.page.imgHeight / widget.page.imgWidth)
          .round(),
      part: part,
    );
    return (image: image, part: part, pageWidth: pageWidth);
  }

  /// Null when the page as it is shown, or the detail over it, already has
  /// every pixel there is for this zoom.
  Future<_Detail?> _decodeWhole(int pageWidth) async {
    final size = jpegDecodeSize(widget.page, pageWidth);
    if (size.width <= math.max(widget.savedWidth, _detail?.pageWidth ?? 0)) {
      return null;
    }
    // Not through the image cache: a scan would push out the pages around it.
    final codec = await ui.instantiateImageCodecWithSize(
      await ui.ImmutableBuffer.fromFilePath(
        '${widget.book.imageDirPath}/${widget.page.imageFileName}',
      ),
      getTargetSize: (_, _) =>
          ui.TargetImageSize(width: size.width, height: size.height),
    );
    try {
      return (
        image: (await codec.getNextFrame()).image,
        part: Offset.zero & Size(size.width * 1.0, size.height * 1.0),
        pageWidth: size.width,
      );
    } finally {
      codec.dispose();
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = _detail;
    if (detail == null) return const SizedBox.expand();
    return LayoutBuilder(
      builder: (context, constraints) => Stack(
        children: [
          Positioned.fromRect(
            rect: imageRectToOverlay(
              detail.part,
              scale: constraints.maxWidth / detail.pageWidth,
              offsetX: 0,
              offsetY: 0,
            ),
            child: RawImage(
              image: detail.image,
              fit: BoxFit.fill,
              filterQuality: FilterQuality.medium,
            ),
          ),
        ],
      ),
    );
  }
}
